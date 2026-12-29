package app.denoti.journal

import android.app.Activity
import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

internal class StatsExportChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.denoti.journal/markdown")
    private class Export(val name: String, val bytes: ByteArray, val reply: MethodChannel.Result)
    private var pending: Export? = null

    init {
        channel.setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (pending != null || activity.isFinishing || activity.isDestroyed) {
            return result.error("busy", null, null)
        }
        try {
            when (call.method) {
                "shareText" -> {
                    val text = call.arguments as? String
                    if (text.isNullOrBlank()) return result.error("unsupported", null, null)
                    val send = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, text)
                    }
                    activity.startActivity(Intent.createChooser(send, null))
                    result.success(null)
                }
                "save", "saveCsv" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val csv = call.method == "saveCsv"
                    val name = if (csv) "Denoti.csv" else "Denoti.md"
                    if (bytes == null || call.argument<String>("name") != name) {
                        return result.error("unsupported", null, null)
                    }
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = if (csv) "text/csv" else "text/markdown"
                        putExtra(Intent.EXTRA_TITLE, name)
                    }
                    pending = Export(name, bytes, result)
                    activity.startActivityForResult(intent, REQUEST)
                }
                else -> result.notImplemented()
            }
        } catch (_: Exception) {
            pending = null
            result.error("unavailable", null, null)
        }
    }

    fun onActivityResult(resultCode: Int, data: Intent?) {
        val export = pending ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null
            return export.reply.success(null)
        }
        // Only write to the system picker's destination. Never stage a file in Downloads.
        thread(name = "Denoti report export") {
            val success = try {
                require(uri.scheme == "content")
                requireNotNull(activity.contentResolver.openOutputStream(uri, "wt")).use {
                    it.write(export.bytes)
                }
                true
            } catch (_: Exception) {
                false
            }
            activity.runOnUiThread {
                if (pending !== export) return@runOnUiThread
                pending = null
                if (success) export.reply.success(export.name)
                else export.reply.error("write", null, null)
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pending?.reply?.success(null)
        pending = null
    }

    companion object {
        const val REQUEST = 0x3A27
    }
}
