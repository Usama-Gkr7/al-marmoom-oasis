package ae.almarmoom.oasis_app

/** One order's live state from a send-push live update, and what its Photo card says at that step. */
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
    /** A photo built into the app (its name) or an admin upload (https URL). */
    val photo: String?,
    /** The illustration shown when there is no photo. */
    val art: String?,
) {
    /** Collected, finished or cancelled: the card goes away. */
    val isOver: Boolean get() = status == "served" || status == "cancelled"

    /** Food ready or your turn: the card alerts once and can be swiped away. */
    val isArrived: Boolean get() = status == "ready"

    /** The step names under the bars: three for food, two for a ride ticket. */
    val steps: List<String> get() = if (isFood) listOf("Received", "Cooking", "Ready") else listOf("In line", "Your turn")

    /** Which of [steps] is happening now. */
    val currentStep: Int
        get() = when {
            !isFood -> if (isArrived) 1 else 0
            status == "paid" -> 0
            status == "cooking" -> 1
            else -> 2
        }

    /** Small gold line above the title: the order and its step, for example "ORDER #A149 · COOKING". */
    fun label(): String = "${if (isFood) "ORDER" else "TICKET"} #$number · ${steps[currentStep].uppercase()}"

    /** The big line. */
    fun title(nowMs: Long): String {
        val left = minutesLeft(nowMs)
        return when {
            isFood && isArrived -> "Ready to collect"
            isFood && left == null -> "Taking a little longer"
            isFood -> "Ready in $left min"
            isArrived -> "It's your turn"
            ahead <= 0 -> "You're next"
            ahead == 1 -> "1 rider ahead"
            else -> "$ahead riders ahead"
        }
    }

    /** What was ordered and where. */
    fun detail(): String = when {
        isFood && isArrived -> "Show #$number at the café counter"
        isFood -> "$items · Café counter"
        isArrived -> "Go to ${station ?: "the activity desk"} now"
        else -> listOfNotNull(activity ?: items.ifBlank { null }, station).joinToString(" · ")
    }

    /** How full each step bar is, from 0 to 1. */
    fun fills(nowMs: Long): FloatArray {
        if (!isFood) {
            // The line bar fills up as fewer riders are ahead; your turn fills both.
            val line = if (isArrived) 1f else (0.85f - 0.15f * ahead).coerceIn(0.3f, 0.85f)
            return floatArrayOf(line, if (isArrived) 1f else 0f)
        }
        return when (status) {
            "paid" -> floatArrayOf(0.5f, 0f, 0f)
            "cooking" -> {
                val share = minutesSincePlaced(nowMs) / prepMinutes.coerceAtLeast(1).toFloat()
                floatArrayOf(1f, (0.15f + 0.8f * share).coerceIn(0.15f, 0.95f), 0f)
            }
            else -> floatArrayOf(1f, 1f, 1f)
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
                photo = data["photo"]?.takeIf { it.isNotBlank() },
                art = data["art"]?.takeIf { it.isNotBlank() },
            )
        }
    }
}
