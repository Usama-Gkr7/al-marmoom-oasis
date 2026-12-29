package ae.almarmoom.oasis_app

import android.annotation.SuppressLint
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BlurMaskFilter
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Shader
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

/**
 * The pinned live order card: one notification per order, updated in place at every step. Silent
 * while the order moves along; one alert (sound and vibration) when the food is ready or it is the
 * guest's turn; gone once it is collected, finished or cancelled.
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
        val title = order.title()
        val detail = order.detail(now)
        val collapsed = RemoteViews(context.packageName, R.layout.live_order_collapsed).apply {
            setTextViewText(R.id.live_title, title)
            setTextViewText(R.id.live_detail, detail)
        }
        val expanded = RemoteViews(context.packageName, R.layout.live_order_expanded).apply {
            setTextViewText(R.id.live_title, title)
            setTextViewText(R.id.live_detail, detail)
            setImageViewBitmap(R.id.live_track, drawTrack(context, order, order.progress(now)))
        }

        val notification = NotificationCompat.Builder(context, if (order.isArrived) CHANNEL_READY else CHANNEL_LIVE)
            .setSmallIcon(R.drawable.ic_stat_oasis)
            .setColor(GOLD)
            .setContentTitle(title)
            .setContentText(detail)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setCustomHeadsUpContentView(collapsed)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setCategory(if (order.isArrived) NotificationCompat.CATEGORY_REMINDER else NotificationCompat.CATEGORY_STATUS)
            .setPriority(if (order.isArrived) NotificationCompat.PRIORITY_HIGH else NotificationCompat.PRIORITY_DEFAULT)
            .setOngoing(!order.isArrived)
            .setAutoCancel(order.isArrived)
            .setOnlyAlertOnce(!order.isArrived)
            .setShowWhen(false)
            .setContentIntent(openApp(context, id))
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

    private fun openApp(context: Context, requestCode: Int): PendingIntent {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /**
     * The story track as one picture on a transparent background, so it sits on the phone's own
     * panel (light or dark): a faint gold path from the start (kitchen or stables) to the end
     * (counter or your station), the gold part already travelled, and the traveller in a glowing
     * gold disc where the order is now. The ends are padded so the traveller is never cut off.
     */
    private fun drawTrack(context: Context, order: LiveOrder, progress: Float): Bitmap {
        val w = 960
        val h = 132
        val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cy = h / 2f
        val r = 46f // traveller
        val endR = 24f // start and end stops
        val left = r + 18f
        val right = w - r - 18f
        val x = left + (right - left) * progress.coerceIn(0f, 1f)

        val foil = LinearGradient(
            left, 0f, right, 0f,
            intArrayOf(0xFFB9852E.toInt(), 0xFFD9A94E.toInt(), 0xFFE8C77E.toInt(), 0xFFC89640.toInt(), 0xFFD9A94E.toInt()),
            null, Shader.TileMode.CLAMP,
        )
        canvas.drawLine(left, cy, right, cy, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = 0x66C9A25A
            strokeWidth = 4f
            strokeCap = Paint.Cap.ROUND
        })
        canvas.drawLine(left, cy, x, cy, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = foil
            strokeWidth = 8f
            strokeCap = Paint.Cap.ROUND
        })

        val (startIcon, endIcon) = if (order.isFood) {
            R.drawable.ic_live_chef to (if (order.isArrived) R.drawable.ic_live_counter else R.drawable.ic_live_cloche)
        } else {
            R.drawable.ic_live_stable to R.drawable.ic_live_pin
        }
        drawStop(context, canvas, left, cy, endR, startIcon, lit = true, foil = foil)
        if (!order.isArrived) drawStop(context, canvas, right, cy, endR, endIcon, lit = false, foil = foil)

        // The traveller: a soft gold glow, the gold disc and the icon in deep brown.
        canvas.drawCircle(x, cy, r + 8f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = 0x55E8C77E
            maskFilter = BlurMaskFilter(12f, BlurMaskFilter.Blur.NORMAL)
        })
        canvas.drawCircle(x, cy, r, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(
                x - r, cy - r, x + r, cy + r,
                intArrayOf(0xFFF6DC98.toInt(), 0xFFD9A94E.toInt(), 0xFFB9852E.toInt()),
                null, Shader.TileMode.CLAMP,
            )
        })
        drawIcon(context, canvas, travellerIcon(order.traveller), x, cy, 52, 0xFF2A1A08.toInt())
        return bitmap
    }

    private fun drawStop(
        context: Context, canvas: Canvas, cx: Float, cy: Float, r: Float, icon: Int, lit: Boolean, foil: Shader,
    ) {
        if (lit) {
            canvas.drawCircle(cx, cy, r, Paint(Paint.ANTI_ALIAS_FLAG).apply { shader = foil })
        } else {
            canvas.drawCircle(cx, cy, r, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 3f
                color = 0xFFC9A25A.toInt()
            })
        }
        drawIcon(context, canvas, icon, cx, cy, 28, if (lit) 0xFF2A1A08.toInt() else 0xFFB8862F.toInt())
    }

    private fun drawIcon(context: Context, canvas: Canvas, res: Int, cx: Float, cy: Float, size: Int, tint: Int) {
        val drawable = ContextCompat.getDrawable(context, res)?.mutate() ?: return
        val dw = drawable.intrinsicWidth.coerceAtLeast(1)
        val dh = drawable.intrinsicHeight.coerceAtLeast(1)
        val scale = size / maxOf(dw, dh).toFloat()
        val iw = (dw * scale).toInt()
        val ih = (dh * scale).toInt()
        drawable.setTint(tint)
        drawable.setBounds((cx - iw / 2f).toInt(), (cy - ih / 2f).toInt(), (cx + iw / 2f).toInt(), (cy + ih / 2f).toInt())
        drawable.draw(canvas)
    }

    private fun travellerIcon(t: LiveOrder.Traveller): Int = when (t) {
        LiveOrder.Traveller.RECEIPT -> R.drawable.ic_live_receipt
        LiveOrder.Traveller.POT -> R.drawable.ic_live_pot
        LiveOrder.Traveller.CLOCHE -> R.drawable.ic_live_cloche
        LiveOrder.Traveller.CAMEL -> R.drawable.ic_live_camel
        LiveOrder.Traveller.HORSE -> R.drawable.ic_live_horse
        LiveOrder.Traveller.HENNA -> R.drawable.ic_live_henna
    }
}
