package app.denoti.journal

import java.util.GregorianCalendar
import java.util.TimeZone

fun main() {
    val previous = TimeZone.getDefault()
    try {
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/Kyiv"))
        fun midnight(year: Int, month: Int, day: Int) =
            GregorianCalendar(year, month - 1, day).timeInMillis

        val start = midnight(2026, 12, 31)
        val next = midnight(2027, 1, 1)
        val timeline = UsageTimeline(start, next + 4_000)
        timeline.event(start - 8_000, 1, "A")
        timeline.event(start - 7_000, 2, "A")
        timeline.event(start - 3_000, 1, "A")
        timeline.event(start + 2_000, 1, "A")
        timeline.event(start + 5_000, 1, "B")
        timeline.event(start + 6_000, 2, "A")
        timeline.event(start + 7_000, 23, "B")
        timeline.event(next - 1_000, 1, "A")
        timeline.event(next + 4_000, 1, "B")
        check(timeline.totals() == mapOf(
            "A" to mapOf(20261231 to 6_000L, 20270101 to 4_000L),
            "B" to mapOf(20261231 to 2_000L),
        ))
        check(timeline.totals()["A"]?.get(20270101) == 4_000L)

        val rollover = UsageTimeline(start, next + 2_000)
        rollover.event(next - 1_000, 1, "A")
        rollover.event(next, 3, "A")
        rollover.event(next, 4, "A")
        rollover.event(next + 1_000, 2, "A")
        check(rollover.totals()["A"] == mapOf(20261231 to 1_000L, 20270101 to 1_000L))

        val screens = UsageTimeline(start, next)
        screens.event(start, 1, "A", "List")
        screens.event(start + 1_000, 2, "A", "List")
        screens.event(start + 1_000, 1, "A", "Details")
        screens.event(start + 2_000, 23, "A", "List")
        screens.event(start + 3_000, 2, "A", "Details")
        screens.event(start + 4_000, 1, "B")
        screens.event(start + 80_000, 27, null)
        check(screens.totals() == mapOf("A" to mapOf(20261231 to 3_000L)))

        val lock = UsageTimeline(start, next)
        lock.event(start, 1, "A")
        lock.event(start + 1_000, 16, null)
        lock.event(start + 2_000, 1, "B")
        lock.event(start + 3_000, 17, null)
        lock.event(start + 4_000, 15, null)
        lock.event(start + 5_000, 1, "B")
        lock.event(start + 6_000, 18, null)
        lock.event(start + 7_000, 1, "A")
        lock.event(start + 9_000, 26, null)
        lock.event(start + 12_000, 27, null)
        lock.event(start + 13_000, 2, "B")
        check(lock.totals() == mapOf("A" to mapOf(20261231 to 3_000L)))

        // A sudden restart drops only the unfinished session. A clean shutdown
        // records its last interval and excludes the subsequent powered-off gap.
        val restart = UsageTimeline(start, next + 10_000)
        restart.event(next - 8_000, 1, "A")
        restart.event(next - 7_000, 2, "A")
        restart.event(next - 6_000, 1, "B")
        restart.event(next + 1_000, 27, null)
        restart.event(next + 2_000, 1, "A")
        restart.event(next + 3_000, 26, null)
        restart.event(next + 4_000, 1, "B")
        restart.event(next + 8_000, 27, null)
        restart.event(next + 9_000, 1, "B")
        check(restart.totals() == mapOf(
            "A" to mapOf(20261231 to 1_000L, 20270101 to 1_000L),
            "B" to mapOf(20270101 to 1_000L),
        ))

        val kyiv = UsageTimeline(start, next + 5_000)
        val utc = UsageTimeline(start, next + 5_000, TimeZone.getTimeZone("UTC"))
        for (clock in listOf(kyiv, utc)) {
            clock.event(next - 1_000, 1, "A")
            clock.event(next + 1_000, 1, "B")
            clock.event(next + 4_000, 2, "B")
        }
        val moved = mutableListOf<Triple<String, Int, Long>>()
        kyiv.movedDays(utc.totals()) { app, date, ms -> moved.add(Triple(app, date, ms)) }
        check(moved == listOf(Triple("A", 20270101, 1_000L), Triple("B", 20270101, 3_000L)))
        check(utc.totals() == mapOf("A" to mapOf(20261231 to 2_000L), "B" to mapOf(20261231 to 3_000L)))
        moved.clear()
        utc.movedDays(kyiv.totals()) { app, date, ms -> moved.add(Triple(app, date, ms)) }
        check(moved == listOf(Triple("B", 20261231, 3_000L)))
        kyiv.movedDays(emptyMap()) { _, _, _ -> error("Incomplete replay must preserve old rows") }
        println("PASS Android clean and unexpected restarts, zone changes in both directions")

        for ((month, day, hours) in listOf(Triple(3, 29, 23), Triple(10, 25, 25))) {
            val first = midnight(2026, month, day)
            val last = midnight(2026, month, day + 1)
            val clock = UsageTimeline(first, last + 1)
            clock.event(first, 1, "A")
            val key = 20260000 + month * 100 + day
            check(clock.totals()["A"] == mapOf(key to hours * 3_600_000L, key + 1 to 1L))
        }
        println("PASS Android foreground intervals, locks, date boundaries and DST")
        checkRules()
    } finally {
        TimeZone.setDefault(previous)
    }
}
