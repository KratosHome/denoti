package app.denoti.journal

import android.app.KeyguardManager
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.DataInputStream
import java.io.File
import java.io.FileNotFoundException
import java.nio.ByteBuffer
import java.security.KeyStore
import java.util.concurrent.Executors
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

internal class DeviceVaultChannel(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.denoti.journal/device_vault")
    private val main = Handler(Looper.getMainLooper())
    private var disposed = false

    init {
        channel.setMethodCallHandler { call, reply ->
            val method = call.method
            if (method != "read" && method != "write" && method != "clear") {
                return@setMethodCallHandler reply.notImplemented()
            }
            val value = call.arguments as? String
            worker.execute {
                try {
                    val response = perform(method, value)
                    main.post { if (!disposed) reply.success(response) }
                } catch (_: Exception) {
                    main.post { if (!disposed) reply.error("unavailable", null, null) }
                }
            }
        }
    }

    fun dispose() {
        disposed = true
        channel.setMethodCallHandler(null)
    }

    private fun perform(method: String, value: String?): String? {
        val manager = checkNotNull(context.getSystemService(KeyguardManager::class.java))
        check(!manager.isDeviceLocked)
        val file = AtomicFile(File(context.noBackupFilesDir, "device-vault-v1"))
        val store = KeyStore.getInstance(PROVIDER).apply { load(null) }
        when (method) {
            "read" -> {
                val bytes = readSealed(file) ?: return null
                val cipher = Cipher.getInstance(TRANSFORMATION)
                val key = store.getKey(ALIAS, null) as SecretKey
                cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, bytes, 0, IV_BYTES))
                val plain = cipher.doFinal(bytes, IV_BYTES, bytes.size - IV_BYTES)
                try {
                    check(!manager.isDeviceLocked)
                    return Charsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(plain)).toString()
                } finally {
                    plain.fill(0)
                }
            }
            "write" -> {
                require(value != null && value.length <= LIMIT)
                val plain = value.toByteArray(Charsets.UTF_8)
                try {
                    require(plain.size <= LIMIT)
                    val key = store.getKey(ALIAS, null) as SecretKey? ?: run {
                        check(readSealed(file) == null)
                        generateKey()
                    }
                    val cipher = Cipher.getInstance(TRANSFORMATION)
                    cipher.init(Cipher.ENCRYPT_MODE, key)
                    check(cipher.iv.size == IV_BYTES)
                    val sealed = cipher.iv + cipher.doFinal(plain)
                    check(!manager.isDeviceLocked)
                    val stream = file.startWrite()
                    try {
                        stream.write(sealed)
                        file.finishWrite(stream)
                    } catch (failure: Exception) {
                        file.failWrite(stream)
                        throw failure
                    }
                    // AtomicFile may report a failed rename only through Android's log.
                    check(sealed.contentEquals(readSealed(file)))
                } finally {
                    plain.fill(0)
                }
            }
            "clear" -> {
                if (store.containsAlias(ALIAS)) store.deleteEntry(ALIAS)
                file.delete()
                check(readSealed(file) == null)
            }
        }
        return null
    }

    private fun readSealed(file: AtomicFile): ByteArray? {
        val input = try {
            file.openRead()
        } catch (failure: FileNotFoundException) {
            if (file.baseFile.exists()) throw failure
            return null
        }
        return input.use {
            val length = it.channel.size()
            check(length in OVERHEAD.toLong()..(LIMIT + OVERHEAD).toLong())
            ByteArray(length.toInt()).also { bytes -> DataInputStream(it).readFully(bytes) }
        }
    }

    private fun generateKey(): SecretKey {
        val settings = KeyGenParameterSpec.Builder(
            ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        ).setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
        // Earlier releases could invalidate these keys when the screen lock changed.
        if (Build.VERSION.SDK_INT >= 35) settings.setUnlockedDeviceRequired(true)
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVIDER).run {
            init(settings.build())
            generateKey()
        }
    }

    private companion object {
        const val ALIAS = "app.denoti.journal.device-vault.v1"
        const val PROVIDER = "AndroidKeyStore"
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val LIMIT = 64 * 1024
        const val IV_BYTES = 12
        const val OVERHEAD = IV_BYTES + 16
        val worker = Executors.newSingleThreadExecutor()
    }
}
