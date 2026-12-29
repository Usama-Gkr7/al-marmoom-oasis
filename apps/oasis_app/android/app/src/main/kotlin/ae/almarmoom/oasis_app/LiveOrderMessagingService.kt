package ae.almarmoom.oasis_app

import com.google.firebase.messaging.RemoteMessage
import io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService

/**
 * Receives Firebase messages in place of the plugin's own service. Live order updates (kind
 * "live_order", sent by the send-push function at every order step) are drawn here as the pinned
 * order card, even when the app is closed; every other message goes to the plugin unchanged.
 */
class LiveOrderMessagingService : FlutterFirebaseMessagingService() {
    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        val data = remoteMessage.data
        if (data["kind"] == "live_order") {
            LiveOrderNotifier.show(applicationContext, LiveOrder.from(data) ?: return)
            return
        }
        super.onMessageReceived(remoteMessage)
    }
}
