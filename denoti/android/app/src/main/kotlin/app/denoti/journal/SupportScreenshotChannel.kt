package app.denoti.journal

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread
import kotlin.math.roundToInt

internal class SupportScreenshotChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.denoti.journal/support_screenshot")
    private var pending: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler { call, reply ->
            if (call.method != "pick") return@setMethodCallHandler reply.notImplemented()
            if (pending != null || activity.isFinishing || activity.isDestroyed) {
                return@setMethodCallHandler reply.error("busy", null, null)
            }
            val picker = if (Build.VERSION.SDK_INT >= 33) {
                Intent(MediaStore.ACTION_PICK_IMAGES)
            } else {
                Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
            }
            pending = reply
            try {
                activity.startActivityForResult(picker.setType("image/*"), REQUEST)
            } catch (_: Exception) {
                pending = null
                reply.error("invalid", null, null)
            }
        }
    }

    fun onActivityResult(resultCode: Int, data: Intent?) {
        val reply = pending ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null
            return reply.success(null)
        }
        thread(name = "Denoti screenshot") {
            var error = "invalid"
            val bytes = try {
                prepare(uri).also { if (it == null) error = "tooLarge" }
            } catch (_: Exception) {
                null
            } catch (_: OutOfMemoryError) {
                error = "tooLarge"
                null
            }
            activity.runOnUiThread {
                if (pending !== reply) return@runOnUiThread
                pending = null
                if (bytes == null) reply.error(error, null, null) else reply.success(bytes)
            }
        }
    }

    private fun readSelection(uri: Uri): ByteArray? {
        require(uri.scheme == "content")
        val input = ByteArrayOutputStream()
        requireNotNull(activity.contentResolver.openInputStream(uri)).use { stream ->
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val count = stream.read(buffer)
                if (count <= 0) break
                if (input.size() + count > 32 * 1024 * 1024) return null
                input.write(buffer, 0, count)
            }
        }
        return input.toByteArray()
    }

    private fun prepare(uri: Uri): ByteArray? {
        val bytes = readSelection(uri) ?: return null
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
        val longer = maxOf(options.outWidth, options.outHeight)
        val shorter = minOf(options.outWidth, options.outHeight)
        require(shorter > 0 && longer <= shorter * 20L)
        if (longer > 32768 || longer * shorter.toLong() > 64_000_000) return null
        options.inJustDecodeBounds = false
        options.inSampleSize = 1
        while (longer / options.inSampleSize > 3600) options.inSampleSize *= 2
        val orientation = try {
            ExifInterface(bytes.inputStream()).getAttributeInt(ExifInterface.TAG_ORIENTATION, 1)
        } catch (_: IOException) {
            // Older Android versions can decode PNG but cannot read its metadata.
            ExifInterface.ORIENTATION_NORMAL
        }
        val source = requireNotNull(BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options))
        val ratio = minOf(1f, 2560f / maxOf(source.width, source.height))
        val width = (source.width * ratio).roundToInt()
        val height = (source.height * ratio).roundToInt()
        require(maxOf(width, height) <= 20 * minOf(width, height))
        val rotated = orientation in 5..8
        val image = Bitmap.createBitmap(
            if (rotated) height else width, if (rotated) width else height, Bitmap.Config.ARGB_8888,
        )
        try {
            // Redraw just the oriented pixels on an opaque surface, dropping metadata.
            val transform = Matrix().apply {
                setTranslate(-source.width / 2f, -source.height / 2f)
                postScale(ratio, ratio)
                when (orientation) {
                    3, 4 -> postRotate(180f)
                    5, 6 -> postRotate(90f)
                    7, 8 -> postRotate(270f)
                }
                if (orientation == 2 || orientation == 4 || orientation == 5 || orientation == 7) {
                    postScale(-1f, 1f)
                }
                postTranslate(image.width / 2f, image.height / 2f)
            }
            Canvas(image).apply {
                drawColor(Color.WHITE)
                drawBitmap(source, transform, Paint(Paint.FILTER_BITMAP_FLAG))
            }
            val output = ByteArrayOutputStream()
            for (quality in intArrayOf(90, 78, 62)) {
                output.reset()
                check(image.compress(Bitmap.CompressFormat.JPEG, quality, output))
                if (output.size() <= 2 * 1024 * 1024) return output.toByteArray()
            }
            return null
        } finally {
            source.recycle()
            image.recycle()
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pending?.success(null)
        pending = null
    }

    companion object {
        const val REQUEST = 0x3A28
    }
}
