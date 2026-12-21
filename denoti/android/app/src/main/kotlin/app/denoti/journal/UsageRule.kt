package app.denoti.journal

import java.util.Calendar
import java.util.GregorianCalendar
import java.util.TimeZone

internal fun Calendar.dayKey() =
    get(Calendar.YEAR) * 10000 + (get(Calendar.MONTH) + 1) * 100 + get(Calendar.DAY_OF_MONTH)

internal fun dayKey(time: Long) = GregorianCalendar().apply { timeInMillis = time }.dayKey()

internal class UsageRule(fields: Map<*, *>) {
    val id = (fields["id"] as String).also { require(it.isNotBlank()) }
    val enabled = fields["enabled"] as Boolean
    val period = fields["period"] as String
    val minutes = fields["minutes"] as Int
    val start = if (period == "custom") fields["start"] as Int else null
    val end = if (period == "custom") fields["end"] as Int else null
    val lead = fields["notifyBefore"]?.let { it as Int }
    val title = fields["alertTitle"] as? String
    val warning = fields["warningText"] as? String
    val reached = fields["reachedText"] as? String

    init {
        val days = when (period) {
            "day" -> 1L
            "week" -> 7L
            "month" -> 31L
            "custom" -> (utcDate(end!!) - utcDate(start!!)) / 86_400_000 + 1
            else -> error("Unknown period")
        }
        require(minutes > 0 && minutes <= days * 1440 && fields["restrictAccess"] == null)
        if (lead != null) {
            require(lead in listOf(0, 5, 10, 15, 30) && lead < minutes)
            require(!title.isNullOrBlank() && !reached.isNullOrBlank() && (lead == 0 || !warning.isNullOrBlank()))
        }
    }

    private fun utcDate(day: Int): Long {
        require(day in 19000101..99991231)
        return GregorianCalendar(TimeZone.getTimeZone("UTC")).apply {
            clear()
            isLenient = false
            set(day / 10000, day / 100 % 100 - 1, day % 100)
        }.timeInMillis
    }

    // Only elapsed dates count. A custom range includes both end dates.
    fun dates(now: Long): IntRange {
        val date = GregorianCalendar().apply { timeInMillis = now }
        val today = date.dayKey()
        when (period) {
            "custom" -> return start!!..minOf(end!!, today)
            "week" -> date.add(Calendar.DAY_OF_MONTH, -(date[Calendar.DAY_OF_WEEK] + 5) % 7)
            "month" -> date.set(Calendar.DAY_OF_MONTH, 1)
        }
        return date.dayKey()..today
    }

    fun active(today: Int) = enabled && lead != null &&
        (start == null || today >= start) && (end == null || today <= end)

    // A late check delivers only the highest crossed threshold for this period.
    fun alert(now: Long, usedMs: Long, previous: String?): Pair<String, String>? {
        val lead = lead ?: return null
        val today = dayKey(now)
        if (!active(today)) return null
        val key = "$period.${dates(now).first}.$end.$minutes"
        if (previous == key) return null
        if (usedMs >= minutes * 60_000L) return key to reached!!
        if (lead > 0 && usedMs >= (minutes - lead) * 60_000L && previous != "$key.warning") {
            return "$key.warning" to warning!!
        }
        return null
    }
}
