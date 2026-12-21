package app.denoti.journal

import android.Manifest
import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

internal class UsageNotifications(private val activity: Activity, messenger: BinaryMessenger) {
    private val alerts = MethodChannel(messenger, "app.denoti.journal/alerts")
    private val navigation = MethodChannel(messenger, "app.denoti.journal/navigation")
    private var permission: MethodChannel.Result? = null
    private var pending = consumeTap(activity.intent)

    init {
        alerts.setMethodCallHandler { call, result ->
            when (call.method) {
                "requestPermission" -> request(result)
                "settings" -> result.success(openSettings())
                else -> result.notImplemented()
            }
        }
        navigation.setMethodCallHandler { call, result ->
            if (call.method != "takePending") return@setMethodCallHandler result.notImplemented()
            result.success(if (pending) "apps" else null)
            pending = false
        }
    }

    // Only Flutter decides when the journal is unlocked and safe to navigate.
    fun onIntent(intent: Intent) {
        if (!consumeTap(intent)) return
        pending = true
        navigation.invokeMethod("pending", null)
    }

    private fun consumeTap(intent: Intent): Boolean {
        if (intent.action != OPEN_LIMITS || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) {
            return false
        }
        intent.action = null
        return true
    }

    private fun request(result: MethodChannel.Result) {
        if (permission != null || activity.isFinishing || activity.isDestroyed) return result.success("failed")
        if (Build.VERSION.SDK_INT >= 33 &&
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            permission = result
            try {
                activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST)
            } catch (_: RuntimeException) {
                permission = null
                result.success("failed")
            }
        } else {
            result.success(status())
        }
    }

    fun onPermissionResult(requestCode: Int) {
        if (requestCode != REQUEST) return
        val result = permission ?: return
        permission = null
        result.success(status())
    }

    private fun status(): String {
        val manager = activity.getSystemService(NotificationManager::class.java) ?: return "failed"
        return if (enabled(manager)) "ok" else "denied"
    }

    private fun openSettings(): Boolean {
        val details = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${activity.packageName}"))
        val settings = if (Build.VERSION.SDK_INT >= 26) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
        } else details
        return try {
            activity.startActivity(settings)
            true
        } catch (_: RuntimeException) {
            settings !== details && runCatching { activity.startActivity(details) }.isSuccess
        }
    }

    fun dispose() {
        alerts.setMethodCallHandler(null)
        navigation.setMethodCallHandler(null)
        permission?.success("failed")
        permission = null
    }

    companion object {
        private const val REQUEST = 2610
        private const val CHANNEL = "app_limits"
        private const val OPEN_LIMITS = "app.denoti.journal.OPEN_LIMITS"

        private fun enabled(manager: NotificationManager): Boolean =
            manager.areNotificationsEnabled() && (Build.VERSION.SDK_INT < 26 ||
                manager.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE)

        fun allowed(context: Context) = context.getSystemService(NotificationManager::class.java)?.let(::enabled) == true

        fun show(context: Context, id: String, title: String, body: String): Boolean {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return false
            if (!enabled(manager)) return false
            val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return false
            launch.action = OPEN_LIMITS
            launch.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            val tap = PendingIntent.getActivity(context, REQUEST, launch, PendingIntent.FLAG_IMMUTABLE)
            @Suppress("DEPRECATION")
            val builder = if (Build.VERSION.SDK_INT >= 26) {
                manager.createNotificationChannel(NotificationChannel(CHANNEL, title, NotificationManager.IMPORTANCE_DEFAULT))
                Notification.Builder(context, CHANNEL)
            } else Notification.Builder(context).setDefaults(Notification.DEFAULT_ALL)
            val alert = builder.setContentTitle(title)
                .setContentText(body)
                .setSmallIcon(R.drawable.ic_usage_notification)
                .setContentIntent(tap)
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setAutoCancel(true)
                .build()
            return try {
                manager.notify(id, REQUEST, alert)
                true
            } catch (_: SecurityException) {
                false
            }
        }

        fun cancel(context: Context, id: String) {
            context.getSystemService(NotificationManager::class.java)?.cancel(id, REQUEST)
        }
    }
}
