package app.denoti.journal

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.database.DatabaseUtils
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import org.json.JSONObject
import java.util.Calendar
import java.util.GregorianCalendar
import java.util.TimeZone

// Independent of the journal, its export and its sync queue.
internal class UsageStore(private val context: Context) :
    SQLiteOpenHelper(context, "app-usage.db", null, 1) {
    private val prefs = context.getSharedPreferences("app-usage", Context.MODE_PRIVATE)
    private val packages = context.packageManager

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE daily(app TEXT NOT NULL, day INTEGER NOT NULL, ms INTEGER NOT NULL, PRIMARY KEY(app, day))")
        db.execSQL("CREATE INDEX usage_days ON daily(day)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) = Unit

    // Android retains recent events even when Denoti isn't running. Rebuild
    // complete local days, never add the same foreground interval twice.
    private fun collect(now: Long, force: Boolean) {
        val last = prefs.getLong("updated", 0L)
        val zone = TimeZone.getDefault()
        val oldZone = prefs.getString("zone", null)?.takeIf { it != zone.id }
        if (!force && oldZone == null && now - last in 0L..30_000L && dayKey(now) == dayKey(last)) return
        val manager = checkNotNull(context.getSystemService(UsageStatsManager::class.java))
        val date = GregorianCalendar(zone).apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        repeat(7) { if (oldZone != null || last < date.timeInMillis) date.add(Calendar.DATE, -1) }
        val timeline = UsageTimeline(date.timeInMillis, now, zone)
        val previous = oldZone?.let { UsageTimeline(timeline.from, last, TimeZone.getTimeZone(it)) }
        // Carry a session across midnight without including yesterday's time.
        date.add(Calendar.DATE, -1)
        val events = checkNotNull(manager.queryEvents(date.timeInMillis, now))
        val event = UsageEvents.Event()
        while (events.getNextEvent(event)) {
            if (Thread.currentThread().isInterrupted) return
            timeline.event(event.timeStamp, event.eventType, event.packageName, event.className)
            previous?.event(event.timeStamp, event.eventType, event.packageName, event.className)
        }
        val apps = timeline.totals().filterKeys { packages.getLaunchIntentForPackage(it) != null }
        if (!UsageChannel.allowed(context)) return
        val db = writableDatabase
        db.beginTransaction()
        try {
            previous?.movedDays(apps) { app, day, ms ->
                // Keep history when Android only supplied part of the old day.
                db.delete("daily", "app=? AND day=? AND ms<=?", arrayOf(app, day.toString(), ms.toString()))
            }
            db.compileStatement("INSERT OR REPLACE INTO daily(app,day,ms) VALUES(?,?,?)").use { write ->
                for ((id, days) in apps) {
                    write.bindString(1, id)
                    for ((day, ms) in days) {
                        write.bindLong(2, day.toLong())
                        write.bindLong(3, ms)
                        write.executeInsert()
                    }
                }
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
        prefs.edit().putLong("updated", now).putString("zone", zone.id).apply()
    }

    @Suppress("DEPRECATION")
    private fun name(id: String): String = try {
        packages.getApplicationInfo(id, 0).loadLabel(packages).toString().trim().ifEmpty { id }
    } catch (_: PackageManager.NameNotFoundException) {
        id
    }

    private fun linkFields(id: String): Map<String, Any?> {
        val link = prefs.getString("link:$id", null)
        return mapOf(
            "planID" to link?.takeIf { it.startsWith("plan:") }?.substringAfter(':')?.toLongOrNull(),
            "areaID" to link?.takeIf { it.startsWith("area:") }?.substringAfter(':')
        )
    }

    fun report(from: Long, to: Long, force: Boolean): Map<String, Any> {
        require(from < to)
        val limits = refresh(force) ?: return mapOf("enabled" to false, "apps" to emptyList<Any>())
        val grouped = mutableMapOf<String, MutableMap<String, Long>>()
        readableDatabase.rawQuery(
            "SELECT app,day,ms FROM daily WHERE day >= ? AND day < ?",
            arrayOf(dayKey(from).toString(), dayKey(to).toString())
        ).use { rows ->
            while (rows.moveToNext()) {
                val days = grouped.getOrPut(rows.getString(0)) { mutableMapOf() }
                days[rows.getString(1)] = rows.getLong(2)
            }
        }
        val apps = grouped.map { (id, days) ->
            mapOf(
                "bundleID" to id, "name" to name(id), "days" to days, "milliseconds" to days.values.sum()
            ) + linkFields(id)
        }.sortedByDescending { it["milliseconds"] as Long }
        if (!UsageChannel.allowed(context)) {
            revoke()
            return mapOf("enabled" to false, "apps" to emptyList<Any>())
        }
        return mapOf("enabled" to true, "apps" to apps, "limits" to limits)
    }

    fun setLink(fields: Map<*, *>): Boolean {
        val id = fields["bundleID"] as String
        val area = fields["areaID"] as? String
        val plan = fields["planID"] as? Number
        require(id.isNotBlank() && (area == null || plan == null))
        val link = when {
            plan != null -> "plan:${plan.toLong()}"
            area != null -> "area:$area"
            else -> null
        }
        return prefs.edit().putString("link:$id", link).commit()
    }

    private fun rules() = prefs.all.mapNotNull { (key, value) ->
        if (!key.startsWith("limit:")) return@mapNotNull null
        val json = JSONObject(value as String)
        UsageRule(json.keys().asSequence().associateWith { json.get(it) })
    }

    private fun used(rule: UsageRule, now: Long): Long {
        val range = rule.dates(now)
        return DatabaseUtils.longForQuery(readableDatabase,
            "SELECT COALESCE(SUM(ms), 0) FROM daily WHERE app = ? AND day BETWEEN ? AND ?",
            arrayOf(rule.id, range.first.toString(), range.last.toString()))
    }

    private fun schedule(now: Long, limits: List<UsageRule>): Boolean {
        val today = dayKey(now)
        val next = dayKey(now + UsageJob.NORMAL_INTERVAL)
        val alerts = limits.any { it.active(today) || it.active(next) }
        return UsageJob.schedule(context, alerts && UsageNotifications.allowed(context))
    }

    fun setLimit(fields: Map<*, *>): Boolean {
        val id = fields["id"] as String
        val rule = if (fields["remove"] == true) null else UsageRule(fields)
        val now = System.currentTimeMillis()
        val scheduled = schedule(now, rules().filterNot { it.id == id } + listOfNotNull(rule))
        if (!scheduled && rule?.enabled == true && rule.lead != null) return false
        // Saving a limit must not replay a notification for time already used.
        val baseline = rule?.alert(now, used(rule, now), null)?.first
        val saved = prefs.edit()
            .putString("limit:$id", if (rule == null) null else JSONObject(fields).toString())
            .putString("sent:$id", baseline)
            .commit()
        if (saved) UsageNotifications.cancel(context, id)
        return saved
    }

    fun revoke() {
        UsageJob.cancel(context)
        if (!prefs.contains("updated") || prefs.getBoolean("revoked", false)) return
        for (rule in rules()) UsageNotifications.cancel(context, rule.id)
        prefs.edit().putBoolean("revoked", true).apply()
    }

    // A revoked query must not proceed to load the cached report or app labels.
    fun refresh(force: Boolean = true): List<Map<String, Any?>>? {
        val now = System.currentTimeMillis()
        val restored = prefs.getBoolean("revoked", false)
        try {
            collect(now, force || restored)
        } catch (error: Exception) {
            // Usage access can be revoked during queryEvents, after the initial check.
            if (UsageChannel.allowed(context)) throw error
            revoke()
            return null
        }
        if (Thread.currentThread().isInterrupted) return emptyList()
        if (!UsageChannel.allowed(context)) {
            revoke()
            return null
        }
        val limits = rules()
        schedule(now, limits)
        val result = limits.map { rule ->
            val id = rule.id
            val name = name(id)
            val ms = used(rule, now)
            val sent = "sent:$id"
            val alert = rule.alert(now, ms, prefs.getString(sent, null))
            if (alert != null && (restored || UsageNotifications.show(context, id, rule.title!!, "$name · ${alert.second}"))) {
                prefs.edit().putString(sent, alert.first).commit()
            }
            mapOf(
                "id" to id, "name" to name, "enabled" to rule.enabled, "period" to rule.period,
                "minutes" to rule.minutes, "start" to rule.start, "end" to rule.end,
                "notifyBefore" to rule.lead, "usedMs" to ms
            ) + linkFields(id)
        }
        if (restored) prefs.edit().remove("revoked").apply()
        return result
    }
}
