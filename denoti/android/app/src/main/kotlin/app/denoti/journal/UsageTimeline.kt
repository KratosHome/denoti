package app.denoti.journal

import java.util.Calendar
import java.util.GregorianCalendar
import java.util.TimeZone

// Use a single foreground interval even if multiple activities are resumed in split screen.
internal class UsageTimeline(val from: Long, val to: Long, zone: TimeZone = TimeZone.getDefault()) {
    private val days = mutableMapOf<String, MutableMap<Int, Long>>()
    private val calendar = GregorianCalendar(zone)
    private var foreground: String? = null
    private var currentActivity: String? = null
    private var since = Long.MIN_VALUE
    private var interactive = true
    private var locked = false

    // UsageEvents.Event values are inlined so the same logic can run on the JVM.
    fun event(time: Long, type: Int, app: String?, activity: String? = null) {
        if (time < since || time >= to) return
        when (type) {
            1, 4 -> { // ACTIVITY_RESUMED or continuation after a daily rollover
                if (!interactive || locked) return
                if (app != foreground) {
                    close(time)
                    foreground = app?.takeIf { it.isNotBlank() }
                }
                currentActivity = activity
            }
            2, 3, 23 -> { // ACTIVITY_PAUSED, end of day or ACTIVITY_STOPPED
                if (app == foreground && (activity == null || currentActivity == null || activity == currentActivity)) {
                    close(time)
                }
            }
            15 -> interactive = true
            16 -> {
                interactive = false
                close(time)
            }
            17 -> {
                locked = true
                close(time)
            }
            18 -> locked = false
            26 -> { // DEVICE_SHUTDOWN
                close(time)
                interactive = false
            }
            27 -> { // A reboot without a shutdown event leaves no reliable end time.
                foreground = null
                currentActivity = null
                since = time
                interactive = true
                locked = false
            }
        }
    }

    fun totals(): Map<String, Map<Int, Long>> {
        close(to)
        return days
    }

    // A zone change can move a whole session to a different date, leaving no
    // replacement row for its old date. Only visit days we could reconstruct.
    fun movedDays(current: Map<String, Map<Int, Long>>, remove: (String, Int, Long) -> Unit) {
        for ((app, before) in totals()) {
            val after = current[app] ?: continue
            for ((day, ms) in before) {
                if (day !in after) remove(app, day, ms)
            }
        }
    }

    private fun close(end: Long) {
        val app = foreground
        var start = maxOf(from, since)
        foreground = null
        currentActivity = null
        since = end
        if (app == null || start >= end) return
        val values = days.getOrPut(app) { mutableMapOf() }
        while (start < end) {
            calendar.timeInMillis = start
            val day = calendar.dayKey()
            // A local day can be shorter or longer than 24 hours.
            calendar.add(Calendar.DAY_OF_MONTH, 1)
            calendar.set(Calendar.HOUR_OF_DAY, 0)
            calendar.set(Calendar.MINUTE, 0)
            calendar.set(Calendar.SECOND, 0)
            calendar.set(Calendar.MILLISECOND, 0)
            val stop = minOf(end, calendar.timeInMillis)
            values[day] = (values[day] ?: 0L) + (stop - start)
            start = stop
        }
    }
}
