package app.denoti.journal

import android.app.Activity
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

internal class UsageChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.denoti.journal/app-time")
    private val main = Handler(Looper.getMainLooper())
    @Volatile private var disposed = false

    init {
        val context = activity.applicationContext
        channel.setMethodCallHandler { call, reply ->
            if (call.method == "androidUsageSettings") {
                return@setMethodCallHandler reply.success(openSettings())
            }
            val work: () -> Any? = when (call.method) {
                "androidUsage" -> ({
                    val from = checkNotNull(call.argument<Number>("from")).toLong()
                    val to = checkNotNull(call.argument<Number>("to")).toLong()
                    if (!allowed(context)) {
                        UsageStore(context).use { it.revoke() }
                        mapOf("enabled" to false, "apps" to emptyList<Any>())
                    } else UsageStore(context).use { it.report(from, to, call.argument<Boolean>("refresh") == true) }
                })
                "androidSetUsageLink" -> ({ allowed(context) && UsageStore(context).use {
                    it.setLink(call.arguments as Map<*, *>)
                } })
                "androidSetUsageLimit" -> ({ allowed(context) && UsageStore(context).use {
                    it.setLimit(call.arguments as Map<*, *>)
                } })
                "androidAppIcon" -> ({ if (allowed(context)) icon(call.arguments as String) else null })
                else -> return@setMethodCallHandler reply.notImplemented()
            }
            val queue = if (call.method == "androidAppIcon") icons else worker
            queue.execute {
                if (disposed) return@execute
                try {
                    val value = work()
                    main.post { if (!disposed) reply.success(value) }
                } catch (_: Exception) {
                    main.post { if (!disposed) reply.error("usageUnavailable", null, null) }
                }
            }
        }
    }

    fun dispose() {
        disposed = true
        channel.setMethodCallHandler(null)
    }

    private fun openSettings(): Boolean {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        val details = Intent(intent).setData(Uri.parse("package:${activity.packageName}"))
        return runCatching { activity.startActivity(details) }.isSuccess ||
            runCatching { activity.startActivity(intent) }.isSuccess
    }

    private fun icon(id: String): ByteArray? = runCatching {
        val drawable = activity.packageManager.getApplicationIcon(id)
        val bitmap = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888)
        try {
            drawable.setBounds(0, 0, 96, 96)
            drawable.draw(Canvas(bitmap))
            val bytes = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, bytes)
            bytes.toByteArray()
        } finally {
            bitmap.recycle()
        }
    }.getOrNull()

    companion object {
        // Reports, edits and background checks share the same ordered queue.
        val worker = Executors.newSingleThreadExecutor()
        private val icons = Executors.newSingleThreadExecutor()

        @Suppress("DEPRECATION")
        fun allowed(context: Context): Boolean {
            val ops = context.getSystemService(AppOpsManager::class.java) ?: return false
            val op = AppOpsManager.OPSTR_GET_USAGE_STATS
            val mode = if (Build.VERSION.SDK_INT >= 29) {
                ops.unsafeCheckOpNoThrow(op, Process.myUid(), context.packageName)
            } else ops.checkOpNoThrow(op, Process.myUid(), context.packageName)
            return mode == AppOpsManager.MODE_ALLOWED
        }
    }
}
