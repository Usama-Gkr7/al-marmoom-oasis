package ae.almarmoom.oasis_app

import android.annotation.SuppressLint
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.text.SpannableString
import android.text.style.StyleSpan
import android.view.View
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import java.net.HttpURLConnection
import java.net.URL

/**
 * The pinned live order Photo card: one notification per order, updated in place at every step. Silent
 * while the order moves along; one alert (sound and vibration) when the food is ready or it is the
 * guest's turn; gone once it is collected, finished or cancelled, or when the guest taps it to
 * open the app (the next step posts it again).
 */
object LiveOrderNotifier {
    private const val TAG = "LiveOrder"
    private const val CHANNEL_LIVE = "live_orders"
    private const val CHANNEL_READY = "live_orders_ready"
    private const val GOLD = 0xFFB8862F.toInt()

    @SuppressLint("MissingPermission") // checked with areNotificationsEnabled before posting
    fun show(context: Context, order: LiveOrder) {
        val manager = NotificationManagerCompat.from(context)
        val id = order.orderId.hashCode()
        if (order.isOver) {
            manager.cancel(order.orderId, id)
            return
        }
        if (!manager.areNotificationsEnabled()) return
        ensureChannels(context)

        val now = System.currentTimeMillis()
        val label = order.label()
        val title = order.title(now)
        val detail = order.detail()
        val photo = loadPhoto(context, order)
        val collapsed = RemoteViews(context.packageName, R.layout.live_order_collapsed).apply {
            setTextViewText(R.id.live_label, label)
            setTextViewText(R.id.live_title, title)
            if (photo != null) setImageViewBitmap(R.id.live_photo, photo) else setViewVisibility(R.id.live_photo, View.GONE)
        }
        val expanded = RemoteViews(context.packageName, R.layout.live_order_expanded).apply {
            setTextViewText(R.id.live_label, label)
            setTextViewText(R.id.live_title, title)
            setTextViewText(R.id.live_detail, detail)
            if (photo != null) setImageViewBitmap(R.id.live_photo, photo) else setViewVisibility(R.id.live_photo, View.GONE)
            setImageViewBitmap(R.id.live_bars, drawBars(order.fills(now)))
            setSteps(context, this, order)
        }

        val notification = NotificationCompat.Builder(context, if (order.isArrived) CHANNEL_READY else CHANNEL_LIVE)
            .setSmallIcon(R.drawable.ic_stat_oasis)
            .setColor(GOLD)
            .setContentTitle(title)
            .setContentText("$label · $detail")
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setCustomHeadsUpContentView(collapsed)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setCategory(if (order.isArrived) NotificationCompat.CATEGORY_REMINDER else NotificationCompat.CATEGORY_STATUS)
            .setPriority(if (order.isArrived) NotificationCompat.PRIORITY_HIGH else NotificationCompat.PRIORITY_DEFAULT)
            .setOngoing(!order.isArrived)
            // A tap opens the app and closes the card; the next step brings it back.
            .setAutoCancel(true)
            .setOnlyAlertOnce(!order.isArrived)
            .setShowWhen(false)
            .setContentIntent(openApp(context, id, order.orderId))
            .build()
        try {
            manager.notify(order.orderId, id, notification)
        } catch (e: SecurityException) {
            Log.w(TAG, "Notifications are not allowed", e)
        }
    }

    private fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val system = context.getSystemService(NotificationManager::class.java) ?: return
        // Visible on the lock screen and in the panel, but quiet while the order moves along.
        system.createNotificationChannel(
            NotificationChannel(CHANNEL_LIVE, "Live order tracking", NotificationManager.IMPORTANCE_DEFAULT).apply {
                description = "Your order or ride, step by step, on the lock screen"
                setSound(null, null)
                enableVibration(false)
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            },
        )
        system.createNotificationChannel(
            NotificationChannel(CHANNEL_READY, "Order ready and your turn", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "When your food is ready or it is your turn for a ride"
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            },
        )
    }

    /** Opens the app on this order's details (MainActivity reads [MainActivity.EXTRA_ORDER_ID]). */
    private fun openApp(context: Context, requestCode: Int, orderId: String): PendingIntent {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        intent.putExtra(MainActivity.EXTRA_ORDER_ID, orderId)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /** The step names under the bars: the current one in bold gold, those done in grey, the rest muted. */
    private fun setSteps(context: Context, views: RemoteViews, order: LiveOrder) {
        val gold = ContextCompat.getColor(context, R.color.live_title)
        val done = ContextCompat.getColor(context, R.color.live_detail)
        val muted = ContextCompat.getColor(context, R.color.live_muted)
        val ids = if (order.isFood) {
            listOf(R.id.live_step1, R.id.live_step2, R.id.live_step3)
        } else {
            views.setViewVisibility(R.id.live_step2, View.GONE)
            listOf(R.id.live_step1, R.id.live_step3)
        }
        order.steps.forEachIndexed { i, name ->
            val text = SpannableString(name)
            if (i == order.currentStep) text.setSpan(StyleSpan(Typeface.BOLD), 0, name.length, 0)
            views.setTextViewText(ids[i], text)
            views.setTextColor(ids[i], if (i == order.currentStep) gold else if (i < order.currentStep) done else muted)
        }
    }

    /**
     * The gold step bars as one picture on a transparent background, so it sits on the phone's own
     * panel (light or dark): one rounded bar per step, filled in gold as far as the order has come.
     */
    private fun drawBars(fills: FloatArray): Bitmap {
        val w = 960
        val h = 14
        val gap = 12f
        val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val seg = (w - gap * (fills.size - 1)) / fills.size
        val radius = h / 2f
        val track = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0x40C9A25A }
        fills.forEachIndexed { i, fill ->
            val left = i * (seg + gap)
            canvas.drawRoundRect(RectF(left, 0f, left + seg, h.toFloat()), radius, radius, track)
            if (fill > 0f) {
                val right = left + seg * fill.coerceIn(0f, 1f)
                val gold = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    shader = LinearGradient(
                        left, 0f, left + seg, 0f,
                        intArrayOf(0xFFB9852E.toInt(), 0xFFD9A94E.toInt(), 0xFFE8C77E.toInt()),
                        null, Shader.TileMode.CLAMP,
                    )
                }
                canvas.drawRoundRect(RectF(left, 0f, maxOf(right, left + h), h.toFloat()), radius, radius, gold)
            }
        }
        return bitmap
    }

    /**
     * The real photo of the first dish or ride, with rounded corners: an admin upload from our
     * Storage (https), or one of the photos built into the app; the illustration when there is none.
     * Null when nothing can be loaded, so the card shows without a picture.
     */
    private fun loadPhoto(context: Context, order: LiveOrder): Bitmap? {
        val source = runCatching {
            val photo = order.photo
            when {
                photo != null && photo.startsWith("https://") -> download(photo)
                photo != null && SAFE_NAME.matches(photo) -> asset(context, "flutter_assets/assets/images/$photo.webp")
                else -> null
            } ?: order.art?.takeIf { SAFE_NAME.matches(it) }?.let { asset(context, "flutter_assets/assets/art/$it.webp") }
        }.onFailure { Log.w(TAG, "Photo could not be loaded", it) }.getOrNull() ?: return null
        return rounded(source, 192, 40f)
    }

    private fun asset(context: Context, path: String): Bitmap? =
        context.assets.open(path).use { BitmapFactory.decodeStream(it) }

    /** Downloads an admin-uploaded photo from our Supabase Storage only, briefly and size-limited. */
    private fun download(url: String): Bitmap? {
        val host = runCatching { URL(url).host }.getOrNull() ?: return null
        if (!host.endsWith(".supabase.co")) return null
        val connection = (URL(url).openConnection() as HttpURLConnection).apply {
            connectTimeout = 3000
            readTimeout = 3000
        }
        return try {
            if (connection.responseCode != 200 || connection.contentLengthLong > MAX_PHOTO_BYTES) return null
            val bytes = connection.inputStream.use { it.readBytes() }
            if (bytes.size > MAX_PHOTO_BYTES) return null
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
            var sample = 1
            while (bounds.outWidth / (sample * 2) >= 192 && bounds.outHeight / (sample * 2) >= 192) sample *= 2
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, BitmapFactory.Options().apply { inSampleSize = sample })
        } finally {
            connection.disconnect()
        }
    }

    /** Crops the middle square and rounds its corners. */
    private fun rounded(source: Bitmap, size: Int, radius: Float): Bitmap {
        val side = minOf(source.width, source.height)
        val src = Rect((source.width - side) / 2, (source.height - side) / 2, (source.width + side) / 2, (source.height + side) / 2)
        val out = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        canvas.drawRoundRect(RectF(0f, 0f, size.toFloat(), size.toFloat()), radius, radius, paint)
        paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
        canvas.drawBitmap(source, src, Rect(0, 0, size, size), paint)
        return out
    }

    private val SAFE_NAME = Regex("^[a-z0-9_-]{1,64}$")
    private const val MAX_PHOTO_BYTES = 3_000_000
}
