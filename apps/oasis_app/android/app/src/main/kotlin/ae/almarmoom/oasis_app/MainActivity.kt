package ae.almarmoom.oasis_app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hands the order a tapped live-order card points to over to Flutter, which opens its details:
 * from a cold start Flutter asks for it once signed in ("takePending"); while the app runs it is
 * sent at once ("open").
 */
class MainActivity : FlutterActivity() {
    private var pendingOrder: String? = null
    private var channel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        pendingOrder = orderFrom(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takePending") {
                    result.success(pendingOrder)
                    pendingOrder = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val id = orderFrom(intent) ?: return
        val open = channel
        if (open == null) pendingOrder = id else open.invokeMethod("open", id)
    }

    /** The order id from our own notification, if it looks like one (another app could send anything). */
    private fun orderFrom(intent: Intent?): String? {
        val id = intent?.getStringExtra(EXTRA_ORDER_ID) ?: return null
        intent.removeExtra(EXTRA_ORDER_ID)
        return id.takeIf { UUID.matches(it) }
    }

    companion object {
        const val EXTRA_ORDER_ID = "ae.almarmoom.oasis.ORDER_ID"
        private const val CHANNEL = "ae.almarmoom.oasis/order_links"
        private val UUID = Regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")
    }
}
