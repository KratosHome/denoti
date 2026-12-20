package app.denoti.journal

import android.app.Activity
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.credentials.ClearCredentialStateRequest
import androidx.credentials.CredentialManager
import androidx.credentials.CredentialManagerCallback
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import androidx.credentials.exceptions.ClearCredentialException
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.GetCredentialProviderConfigurationException
import androidx.credentials.exceptions.GetCredentialUnsupportedException
import androidx.credentials.exceptions.NoCredentialException
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import com.google.android.libraries.identity.googleid.GoogleIdTokenParsingException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class GoogleSignInChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.denoti.journal/sign_in")
    private val handler = Handler(Looper.getMainLooper())
    private var pending: Request? = null

    init {
        channel.setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "google" && call.method != "clearGoogle") return result.notImplemented()
        if (pending != null || activity.isFinishing || activity.isDestroyed) {
            return result.error("unavailable", null, null)
        }
        val request = Request(result)
        pending = request
        try {
            val manager = CredentialManager.create(activity)
            if (call.method == "clearGoogle") {
                handler.postDelayed(request.timeout, 10_000L)
                manager.clearCredentialStateAsync(
                    ClearCredentialStateRequest(),
                    request.signal,
                    activity::runOnUiThread,
                    object : CredentialManagerCallback<Void?, ClearCredentialException> {
                        override fun onResult(result: Void?) = request.success(null)
                        override fun onError(e: ClearCredentialException) = request.fail("failed")
                    },
                )
            } else {
                signIn(manager, call, request)
            }
        } catch (_: RuntimeException) {
            request.fail("failed")
        }
    }

    private fun signIn(manager: CredentialManager, call: MethodCall, request: Request) {
        val args = call.arguments as? Map<*, *>
        val clientId = args?.get("clientId") as? String
        val nonce = args?.get("nonce") as? String
        if (clientId.isNullOrBlank() || !clientId.endsWith(".apps.googleusercontent.com") ||
            nonce.isNullOrBlank()
        ) {
            return request.fail("failed")
        }
        val option = GetSignInWithGoogleOption.Builder(clientId).setNonce(nonce).build()
        handler.postDelayed(request.timeout, 5 * 60_000L)
        manager.getCredentialAsync(
            activity,
            GetCredentialRequest.Builder().addCredentialOption(option).build(),
            request.signal,
            activity::runOnUiThread,
            request,
        )
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pending?.cancel()
    }

    // Credential Manager can still deliver a callback after activity teardown.
    private inner class Request(private val reply: MethodChannel.Result) :
        CredentialManagerCallback<GetCredentialResponse, GetCredentialException> {
        val signal = CancellationSignal()
        val timeout = Runnable { cancel() }

        fun cancel() {
            fail("cancelled")
            signal.cancel()
        }

        fun success(token: String?) {
            if (pending !== this) return
            if (activity.isFinishing || activity.isDestroyed) return fail("cancelled")
            handler.removeCallbacks(timeout)
            pending = null
            reply.success(token)
        }

        fun fail(code: String) {
            if (pending !== this) return
            handler.removeCallbacks(timeout)
            pending = null
            reply.error(code, null, null)
        }

        override fun onError(e: GetCredentialException) {
            fail(
                when (e) {
                    is GetCredentialCancellationException -> "cancelled"
                    is NoCredentialException,
                    is GetCredentialUnsupportedException,
                    is GetCredentialProviderConfigurationException -> "unavailable"
                    else -> "failed"
                },
            )
        }

        override fun onResult(result: GetCredentialResponse) {
            if (pending !== this) return
            val credential = result.credential
            if (credential !is CustomCredential ||
                credential.type != GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL
            ) {
                return fail("failed")
            }
            val token = try {
                GoogleIdTokenCredential.createFrom(credential.data).idToken
            } catch (_: GoogleIdTokenParsingException) {
                return fail("failed")
            }
            if (token.isBlank()) return fail("failed")
            success(token)
        }
    }
}
