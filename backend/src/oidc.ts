import { createHash, createPrivateKey } from 'node:crypto';
import { createRemoteJWKSet, jwtVerify, SignJWT } from 'jose';

export type Provider = 'apple' | 'google' | 'microsoft';
export type Identity = { provider: Provider; issuer: string; subject: string };
type Proof = { nonce: string; verifier: string };

export interface LoginProvider {
  authorization(input: Proof & { state: string }): string;
  exchange(input: Proof & { code: string }): Promise<Identity>;
  android?: { clientId: string; verify(idToken: string, nonce: string): Promise<Identity> };
}

export type Providers = Partial<Record<Provider, LoginProvider>>;

const apple = 'https://appleid.apple.com';
const google = 'https://accounts.google.com';
const microsoft = 'https://login.microsoftonline.com';
const consumers = '9188040d-6c67-4c5b-b112-36a304b66dad';
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

interface Config {
  provider: Provider;
  clientId: string;
  clientSecret: () => string | Promise<string>;
  issuer: string;
  authorize: string;
  token: string;
  jwks: string;
  tenantId?: string;
  androidClientId?: string;
}

function providerFor(origin: string, config: Config): LoginProvider {
  const { provider, issuer, clientId } = config;
  const redirect = origin + '/v1/auth/callback/' + provider;
  // Endpoints and trusted key sets come only from server configuration, never a token.
  const keys = createRemoteJWKSet(new URL(config.jwks));

  async function verify(token: string, nonce: string, android = false): Promise<Identity> {
    try {
      if (!nonce || typeof token !== 'string' || token.length > 16384) throw new Error();
      const { payload, protectedHeader } = await jwtVerify(token, keys, {
        algorithms: ['RS256'],
        issuer: provider === 'google' ? [issuer, 'accounts.google.com'] : issuer,
        audience: clientId,
        requiredClaims: ['sub', 'exp', 'iat', 'nonce'],
        maxTokenAge: 600,
        clockTolerance: 5,
      });
      const { sub, aud, azp } = payload;
      if (!protectedHeader.kid || payload.nonce !== nonce ||
          typeof sub !== 'string' || !sub.trim() || sub.includes('\0') || Buffer.byteLength(sub) > 255 ||
          (Array.isArray(aud) && aud.length !== 1) ||
          (azp !== undefined && azp !== clientId && !(android && azp === config.androidClientId))) {
        throw new Error();
      }
      if (provider === 'microsoft') {
        if (payload.tid !== config.tenantId) throw new Error();
        const signingKey = keys.jwks()?.keys.find(key => key.kid === protectedHeader.kid);
        // A tenant-scoped key must not authenticate another tenant, even on a shared key set.
        if (!signingKey || ('issuer' in signingKey && signingKey.issuer !== issuer &&
            signingKey.issuer !== microsoft + '/{tenantid}/v2.0')) throw new Error();
      }
      return { provider, issuer, subject: sub };
    } catch {
      // JOSE errors may include an ID token's claims.
      throw new Error('Identity verification failed');
    }
  }

  const login: LoginProvider = {
    authorization({ state, nonce, verifier }) {
      const url = new URL(config.authorize);
      const params = new URLSearchParams({
        client_id: clientId, redirect_uri: redirect, response_type: 'code', state, nonce,
      });
      if (provider === 'apple') {
        // Apple accepts a confidential client JWT and does not advertise PKCE.
        params.set('response_mode', 'form_post');
      } else {
        if (!/^[A-Za-z0-9._~-]{43,128}$/.test(verifier)) throw new Error('Invalid PKCE verifier');
        params.set('scope', 'openid');
        params.set('prompt', 'select_account');
        params.set('code_challenge_method', 'S256');
        params.set('code_challenge', createHash('sha256').update(verifier).digest('base64url'));
      }
      url.search = params.toString();
      return url.toString();
    },

    async exchange({ code, nonce, verifier }) {
      try {
        const body = new URLSearchParams({
          grant_type: 'authorization_code', code,
          redirect_uri: redirect, client_id: clientId, client_secret: await config.clientSecret(),
        });
        if (provider !== 'apple') body.set('code_verifier', verifier);
        const response = await fetch(config.token, {
          method: 'POST', body, redirect: 'error', signal: AbortSignal.timeout(8000),
          headers: { accept: 'application/json' },
        });
        if (response.status !== 200) throw new Error();
        const data = await response.json() as { id_token?: unknown };
        if (typeof data.id_token !== 'string') throw new Error();
        return await verify(data.id_token, nonce);
      } catch {
        throw new Error('Identity exchange failed');
      }
    },
  };
  if (provider === 'google' && config.androidClientId) {
    login.android = { clientId, verify: (token, nonce) => verify(token, nonce, true) };
  }
  return login;
}

function appleSigner(clientId: string, team: string, kid: string, pem: string) {
  try {
    const privateKey = createPrivateKey(pem.replaceAll('\\n', '\n'));
    if (privateKey.asymmetricKeyType !== 'ec' ||
        privateKey.asymmetricKeyDetails?.namedCurve !== 'prime256v1') throw new Error();
    return () => new SignJWT({}).setProtectedHeader({ alg: 'ES256', kid })
      .setIssuer(team).setSubject(clientId).setAudience(apple)
      .setIssuedAt().setExpirationTime('5m').sign(privateKey);
  } catch {
    throw new Error('Invalid APPLE_PRIVATE_KEY');
  }
}

export function configureProviders(env: NodeJS.ProcessEnv): Providers {
  const result: Providers = {};
  const required = (key: string) => {
    const value = env[key]?.trim();
    if (!value) throw new Error('Missing ' + key);
    return value;
  };
  const origin = () => {
    try {
      const url = new URL(required('DENOTI_PUBLIC_ORIGIN'));
      if (url.protocol !== 'https:' || url.href !== url.origin + '/') throw new Error();
      return url.origin;
    } catch {
      throw new Error('Invalid DENOTI_PUBLIC_ORIGIN');
    }
  };
  if (env.GOOGLE_CLIENT_ID || env.GOOGLE_CLIENT_SECRET || env.GOOGLE_ANDROID_CLIENT_ID) {
    const secret = required('GOOGLE_CLIENT_SECRET');
    result.google = providerFor(origin(), {
      provider: 'google', clientId: required('GOOGLE_CLIENT_ID'), clientSecret: () => secret,
      issuer: google, authorize: google + '/o/oauth2/v2/auth',
      token: 'https://oauth2.googleapis.com/token', jwks: 'https://www.googleapis.com/oauth2/v3/certs',
      androidClientId: env.GOOGLE_ANDROID_CLIENT_ID?.trim() || undefined,
    });
  }
  if (env.APPLE_NATIVE_CLIENT_ID || env.APPLE_CLIENT_ID || env.APPLE_TEAM_ID ||
      env.APPLE_KEY_ID || env.APPLE_PRIVATE_KEY) {
    const nativeId = env.APPLE_NATIVE_CLIENT_ID ? required('APPLE_NATIVE_CLIENT_ID') : undefined;
    const webId = env.APPLE_CLIENT_ID ? required('APPLE_CLIENT_ID') : undefined;
    if (nativeId && nativeId !== 'app.denoti.journal') throw new Error('Invalid APPLE_NATIVE_CLIENT_ID');
    if (webId === 'app.denoti.journal') throw new Error('Invalid APPLE_CLIENT_ID');
    const clientId = webId ?? nativeId;
    if (!clientId) throw new Error('Missing APPLE_CLIENT_ID or APPLE_NATIVE_CLIENT_ID');
    // Validate the signing key at startup. Only a Services ID enables web sign-in.
    const clientSecret = appleSigner(clientId, required('APPLE_TEAM_ID'),
      required('APPLE_KEY_ID'), required('APPLE_PRIVATE_KEY'));
    if (webId) {
      result.apple = providerFor(origin(), {
        provider: 'apple', clientId: webId, clientSecret,
        issuer: apple, authorize: apple + '/auth/authorize', token: apple + '/auth/token',
        jwks: apple + '/auth/keys',
      });
    }
  }
  if (env.MICROSOFT_CLIENT_ID || env.MICROSOFT_CLIENT_SECRET) {
    const secret = required('MICROSOFT_CLIENT_SECRET');
    const tenant = env.MICROSOFT_TENANT?.trim().toLowerCase() || 'consumers';
    const tenantId = tenant === 'consumers' ? consumers : tenant;
    if (!uuid.test(tenantId)) throw new Error('Invalid MICROSOFT_TENANT');
    const authority = microsoft + '/' + tenant;
    result.microsoft = providerFor(origin(), {
      provider: 'microsoft', clientId: required('MICROSOFT_CLIENT_ID'), clientSecret: () => secret,
      tenantId, issuer: microsoft + '/' + tenantId + '/v2.0',
      authorize: authority + '/oauth2/v2.0/authorize', token: authority + '/oauth2/v2.0/token',
      jwks: authority + '/discovery/v2.0/keys',
    });
  }
  return result;
}
