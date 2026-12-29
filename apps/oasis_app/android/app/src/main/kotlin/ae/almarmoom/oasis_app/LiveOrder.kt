package ae.almarmoom.oasis_app

/** One order's live state from a send-push live update, and what its card says at that step. */
data class LiveOrder(
    val orderId: String,
    val number: String,
    val isFood: Boolean,
    val status: String,
    val station: String?,
    val ahead: Int,
    /** When the order was placed, in milliseconds since 1970 (UTC). */
    val placedAtMs: Long?,
    val prepMinutes: Int,
    val activity: String?,
    val items: String,
) {
    /** Collected, finished or cancelled: the card goes away. */
    val isOver: Boolean get() = status == "served" || status == "cancelled"

    /** Food ready or your turn: the card alerts once and can be swiped away. */
    val isArrived: Boolean get() = status == "ready"

    /** The traveller on the track: what moves from the start to the end. */
    val traveller: Traveller
        get() = when {
            isFood && status == "paid" -> Traveller.RECEIPT
            isFood && status == "cooking" -> Traveller.POT
            isFood -> Traveller.CLOCHE
            activity.orEmpty().contains("henna", ignoreCase = true) -> Traveller.HENNA
            activity.orEmpty().let { it.contains("horse", true) || it.contains("pony", true) || it.contains("stud", true) } ->
                Traveller.HORSE
            else -> Traveller.CAMEL
        }

    /** How far along the track the traveller is, from 0 to 1. */
    fun progress(nowMs: Long): Float = when {
        isArrived || isOver -> 1f
        isFood && status == "paid" -> 0.14f
        isFood -> {
            // While cooking it walks on with the clock, from a third of the way to just before the counter.
            val share = minutesSincePlaced(nowMs) / prepMinutes.coerceAtLeast(1).toFloat()
            (0.34f + 0.5f * share).coerceIn(0.34f, 0.84f)
        }
        else -> if (ahead <= 0) 0.62f else (0.5f - 0.08f * ahead).coerceAtLeast(0.14f)
    }

    fun title(): String = when {
        isFood -> when (status) {
            "paid" -> "Kitchen has your order"
            "cooking" -> "Cooking your order"
            else -> "Ready to collect"
        }
        isArrived -> "Your turn"
        ahead <= 0 -> "You're next in line"
        ahead == 1 -> "1 rider ahead of you"
        else -> "$ahead riders ahead of you"
    }

    fun detail(nowMs: Long): String {
        val left = minutesLeft(nowMs)
        return when {
            isFood && isArrived -> "Show #$number at the café counter"
            isFood && left == null -> "Taking a little longer than usual · #$number"
            isFood -> "Ready in about $left min · #$number · $items"
            isArrived -> "Go to ${station ?: "the activity desk"} now · #$number"
            else -> "${activity ?: items} · ${station ?: "the activity desk"} · #$number"
        }
    }

    /** Minutes until a food order is likely ready, at least 1; null once it is past that time. */
    private fun minutesLeft(nowMs: Long): Int? {
        val placed = placedAtMs ?: return prepMinutes
        val seconds = (placed + prepMinutes * 60_000L - nowMs) / 1000
        return if (seconds <= 0) null else ((seconds + 59) / 60).toInt().coerceAtLeast(1)
    }

    private fun minutesSincePlaced(nowMs: Long): Float =
        placedAtMs?.let { (nowMs - it) / 60_000f }?.coerceAtLeast(0f) ?: 0f

    enum class Traveller { RECEIPT, POT, CLOCHE, CAMEL, HORSE, HENNA }

    companion object {
        /** Reads a live update; null when it is missing what the card needs. */
        fun from(data: Map<String, String>): LiveOrder? {
            val id = data["order_id"]?.takeIf { it.isNotBlank() } ?: return null
            val number = data["number"]?.takeIf { it.isNotBlank() } ?: return null
            val status = data["status"]?.takeIf { it.isNotBlank() } ?: return null
            return LiveOrder(
                orderId = id,
                number = number,
                isFood = data["type"] == "food",
                status = status,
                station = data["station"]?.takeIf { it.isNotBlank() },
                ahead = data["ahead"]?.toIntOrNull() ?: 0,
                placedAtMs = data["placed_at_ms"]?.toLongOrNull(),
                prepMinutes = data["prep_minutes"]?.toIntOrNull()?.coerceIn(1, 240) ?: 15,
                activity = data["activity"]?.takeIf { it.isNotBlank() },
                items = data["items"].orEmpty(),
            )
        }
    }
}
