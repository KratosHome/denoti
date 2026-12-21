package app.denoti.journal

import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var signIn: GoogleSignInChannel? = null
    private var vault: DeviceVaultChannel? = null
    private var usage: UsageChannel? = null
    private var notifications: UsageNotifications? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        signIn = GoogleSignInChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        vault = DeviceVaultChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        usage = UsageChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        notifications = UsageNotifications(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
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
