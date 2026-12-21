package app.denoti.journal

import java.util.GregorianCalendar

fun checkRules() {
    val fields = mapOf(
        "id" to "reader", "period" to "day", "enabled" to true, "minutes" to 60,
        "notifyBefore" to 10, "alertTitle" to "Limit", "warningText" to "Soon", "reachedText" to "Done"
    )
    val minute = 60_000L
    val first = GregorianCalendar(2026, 11, 31, 12, 0).timeInMillis
    val next = GregorianCalendar(2027, 0, 1, 12, 0).timeInMillis
    val day = UsageRule(fields)
    check(day.dates(first) == 20261231..20261231)
    check(day.alert(first, 50 * minute - 1, null) == null)
    val warning = checkNotNull(day.alert(first, 50 * minute, null))
    check(warning.second == "Soon")
    check(day.alert(first, 58 * minute, warning.first) == null)
    val end = checkNotNull(day.alert(first, 60 * minute, warning.first))
    check(end.second == "Done")
    check(day.alert(first, 75 * minute, null) == end)
    check(day.alert(first, 75 * minute, end.first) == null)
    check(day.alert(first, 51 * minute, end.first) == null)
    check(day.alert(next, 51 * minute, end.first)?.second == "Soon")
    check(UsageRule(fields - "notifyBefore").alert(first, 90 * minute, null) == null)
    check(UsageRule(fields + ("enabled" to false)).alert(first, 90 * minute, null) == null)
    check(UsageRule(fields + ("notifyBefore" to 0)).alert(first, 59 * minute, null) == null)
    val week = UsageRule(fields + ("period" to "week"))
    check(week.dates(next) == 20261228..20270101)
    check(week.dates(GregorianCalendar(2027, 0, 3).timeInMillis).first == 20261228)
    check(week.dates(GregorianCalendar(2027, 0, 4).timeInMillis).first == 20270104)
    val month = UsageRule(fields + ("period" to "month"))
    check(month.dates(first) == 20261201..20261231)
    check(month.dates(next) == 20270101..20270101)
    val dates = fields + mapOf("period" to "custom", "start" to 20261221, "end" to 20270103)
    val custom = UsageRule(dates)
    check(!custom.active(20261220) && !custom.active(20270104))
    check(custom.active(20261221) && custom.active(20270103))
    check(custom.dates(GregorianCalendar(2027, 0, 9).timeInMillis) == 20261221..20270103)
    for (bad in listOf("start" to 20261232, "end" to 20261220, "notifyBefore" to 4,
            "minutes" to 10, "minutes" to 14 * 1440 + 1, "restrictAccess" to true)) {
        check(runCatching { UsageRule(dates + bad) }.isFailure)
    }
    println("PASS Android periods, duration limits, warnings, late checks and duplicates")
}
