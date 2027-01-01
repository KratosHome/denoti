package app.denoti.journal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var report: StatsExportChannel? = null
    private var screenshot: SupportScreenshotChannel? = null
    private var signIn: GoogleSignInChannel? = null
    private var vault: DeviceVaultChannel? = null
    private var usage: UsageChannel? = null
    private var notifications: UsageNotifications? = null
    private var calendarReceiver: BroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        report = StatsExportChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        screenshot = SupportScreenshotChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        signIn = GoogleSignInChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        vault = DeviceVaultChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        usage = UsageChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        notifications = UsageNotifications(this, flutterEngine.dartExecutor.binaryMessenger)
        val calendar = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.denoti.journal/calendar")
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                calendar.invokeMethod("changed", null)
            }
        }
        val changes = IntentFilter().apply {
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
            addAction(Intent.ACTION_DATE_CHANGED)
        }
        calendarReceiver?.let { unregisterReceiver(it) }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, changes, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(receiver, changes)
        }
        calendarReceiver = receiver
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        calendarReceiver?.let { unregisterReceiver(it) }
        calendarReceiver = null
        report?.dispose()
        report = null
        screenshot?.dispose()
        screenshot = null
        usage?.dispose()
        usage = null
        notifications?.dispose()
        notifications = null
        vault?.dispose()
        vault = null
        signIn?.dispose()
        signIn = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        when (requestCode) {
            StatsExportChannel.REQUEST -> report?.onActivityResult(resultCode, data)
            SupportScreenshotChannel.REQUEST -> screenshot?.onActivityResult(resultCode, data)
            else -> super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        notifications?.onIntent(intent)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        notifications?.onPermissionResult(requestCode)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }
}
