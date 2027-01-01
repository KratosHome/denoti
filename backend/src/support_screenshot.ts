import sharp from 'sharp';
import { supportMessage, type SupportMessage } from './support_telegram.js';

const maxBytes = 2 * 1024 * 1024;
const maxSide = 2560;
const maxEncoded = 4 * Math.ceil(maxBytes / 3);
export const screenshotBodyLimit = maxEncoded + 16 * 1024;

// Check the frame and exact end before decoding. Drop all APP/COM segments,
// including embedded thumbnails, profiles and location data.
function singleJpeg(bytes: Buffer): Buffer | null {
  if (bytes.length < 4 || bytes.readUInt16BE(0) !== 0xffd8) return null;
  const parts: Buffer[] = [];
  let start = 0, pos = 2, components = 0, scans = 0;
  for (let segments = 0; segments < 256 && pos < bytes.length; segments++) {
    const markerStart = pos;
    if (bytes[pos++] !== 0xff) return null;
    while (bytes[pos] === 0xff) pos++;
    const marker = bytes[pos++]!;
    if (marker === 0xd9) {
      if (!scans || pos !== bytes.length) return null;
      return parts.length ? Buffer.concat([...parts, bytes.subarray(start)]) : bytes;
    }
    if (pos + 2 > bytes.length) return null;
    const length = bytes.readUInt16BE(pos);
    const end = pos + length;
    if (length < 2 || end > bytes.length) return null;
    if (marker === 0xfe || (marker >= 0xe0 && marker <= 0xef)) {
      if (start < markerStart) parts.push(bytes.subarray(start, markerStart));
      start = end;
    } else if (marker === 0xc0 || marker === 0xc2) {
      if (components || length < 11 || bytes[pos + 2] !== 8) return null;
      const height = bytes.readUInt16BE(pos + 3), width = bytes.readUInt16BE(pos + 5);
      const longer = Math.max(width, height), shorter = Math.min(width, height);
      if (!shorter || longer > maxSide || longer > 20 * shorter) return null;
      components = bytes[pos + 7]!;
      if (![1, 3].includes(components) || length !== 8 + 3 * components) return null;
    } else if (marker === 0xda) {
      const count = bytes[pos + 2];
      if (!count || count > components || length !== 6 + 2 * count || ++scans > 16) return null;
      // Entropy-coded scans escape 0xff and may include restart markers.
      for (pos = end; pos < bytes.length; pos++) {
        if (bytes[pos] !== 0xff) continue;
        const next = bytes[pos + 1]!;
        if (next !== 0 && !(next >= 0xd0 && next <= 0xd7)) break;
        pos++;
      }
      if (pos === end) return null;
      continue;
    } else if (marker !== 0xdb && marker !== 0xc4 && marker !== 0xdd) {
      return null;
    }
    pos = end;
  }
  return null;
}

export async function supportScreenshot(body: unknown): Promise<SupportMessage | null> {
  if (!body || typeof body !== 'object' || Array.isArray(body) || Object.keys(body).length > 6) return null;
  const { screenshot, ...fields } = body as Record<string, unknown>;
  if (typeof screenshot !== 'string' || !screenshot.startsWith('/9j/') || screenshot.length > maxEncoded ||
      screenshot.length % 4 !== 0 || typeof fields.message !== 'string' || fields.message.trim().length > 700) return null;
  const message = supportMessage(fields);
  if (!message || message.text.length > 1024) return null;
  const bytes = Buffer.from(screenshot, 'base64');
  if (bytes.length > maxBytes || bytes.toString('base64') !== screenshot) return null;
  const image = singleJpeg(bytes);
  if (!image) return null;
  try {
    // Only send a fresh JPEG made from fully decoded pixels.
    const photo = sharp(image, { failOn: 'warning', limitInputPixels: maxSide ** 2, ignoreIcc: true })
      .timeout({ seconds: 3 });
    let clean = await photo.jpeg({ quality: 90 }).toBuffer();
    if (clean.length > maxBytes) {
      clean = await photo.resize(1600, 1600, { fit: 'inside', withoutEnlargement: true })
        .jpeg({ quality: 80 }).toBuffer();
    }
    return clean.length <= maxBytes ? { ...message, screenshot: clean } : null;
  } catch {
    return null;
  }
}
