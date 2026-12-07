package com.example.app_blocking_prototype

import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Het vaste tijdvenster, bewaakt door het toestel zelf. De
 * toegankelijkheidsdienst vraagt bij elke gebeurtenis [blocks]; er is dus geen
 * timer nodig om het venster te starten, te stoppen of een pauze te laten
 * aflopen. Zo werkt het ook als de app dicht is.
 *
 * Rekent hetzelfde als `fixed_window.dart` (Dart) en
 * `FixedWindowShared.swift` (iOS). Houd die gelijk.
 */
object FixedWindow {
    const val KEY_SCHEDULE = "windowSchedule"
    const val KEY_PACKAGES = "windowPackages"
    private const val KEY_PAUSED = "windowPausedUntil"
    private const val KEY_STOPPED = "windowStoppedUntil"
    private const val KEY_LOG = "windowPauseLog"
    private const val KEY_BREAK_REQUEST = "windowBreakRequestedAt"

    /** Zo lang blijft een tik op de tag geldig als verzoek om een pauze. */
    private const val REQUEST_MS = 2 * 60_000L

    /** Pauzes ouder dan dit worden vergeten. */
    private const val LOG_DAYS = 8L

    data class Occurrence(val start: Long, val end: Long)

    private data class Day(val weekday: Int, val start: Int, val end: Int)

    private class Schedule(val blockApps: Boolean, val useTag: Boolean, val days: List<Day>)

    private fun schedule(prefs: SharedPreferences): Schedule? {
        val raw = prefs.getString(KEY_SCHEDULE, null) ?: return null
        return try {
            val json = JSONObject(raw)
            val days = ArrayList<Day>()
            val list = json.optJSONArray("days") ?: JSONArray()
            for (i in 0 until list.length()) {
                val d = list.getJSONObject(i)
                days.add(Day(d.getInt("weekday"), d.getInt("start"), d.getInt("end")))
            }
            Schedule(json.optBoolean("blockApps", true), json.optBoolean("useTag", true), days)
        } catch (e: Exception) {
            null
        }
    }

    /** `DateTime.weekday` van Dart: maandag 1, zondag 7. */
    private fun isoWeekday(cal: Calendar): Int = (cal.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1

    private fun at(base: Calendar, dayOffset: Int, minutes: Int): Long {
        val c = base.clone() as Calendar
        c.add(Calendar.DAY_OF_MONTH, dayOffset)
        c.set(Calendar.HOUR_OF_DAY, minutes / 60)
        c.set(Calendar.MINUTE, minutes % 60)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return c.timeInMillis
    }

    /**
     * Het venster dat nu loopt, of null. Een venster van gisteren dat na
     * middernacht doorloopt telt mee; bij overlap wint het laatste einde.
     */
    fun active(prefs: SharedPreferences, now: Long): Occurrence? {
        val schedule = schedule(prefs) ?: return null
        val today = Calendar.getInstance().apply { timeInMillis = now }
        var best: Occurrence? = null
        for (offset in -1..0) {
            val date = (today.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, offset) }
            val weekday = isoWeekday(date)
            for (day in schedule.days) {
                if (day.weekday != weekday) continue
                val nextDay = day.end <= day.start
                val start = at(today, offset, day.start)
                val end = at(today, offset + if (nextDay) 1 else 0, day.end)
                if (now in start until end && (best == null || end > best.end)) {
                    best = Occurrence(start, end)
                }
            }
        }
        return best
    }

    private fun pausedUntil(prefs: SharedPreferences) = prefs.getLong(KEY_PAUSED, 0L)
    private fun stoppedUntil(prefs: SharedPreferences) = prefs.getLong(KEY_STOPPED, 0L)

    fun isPaused(prefs: SharedPreferences, now: Long) = pausedUntil(prefs) > now

    /** Of [pkg] nu dicht moet vanwege het venster. */
    fun blocks(prefs: SharedPreferences, pkg: String, now: Long): Boolean {
        val schedule = schedule(prefs) ?: return false
        if (!schedule.blockApps) return false
        val packages = prefs.getStringSet(KEY_PACKAGES, emptySet()) ?: emptySet()
        if (pkg !in packages) return false
        if (pausedUntil(prefs) > now || stoppedUntil(prefs) > now) return false
        return active(prefs, now) != null
    }

    /** Pauzeert het lopende venster. Geeft het einde van de pauze, of null. */
    fun pause(prefs: SharedPreferences, minutes: Int, now: Long): Long? {
        if (active(prefs, now) == null) return null
        val until = now + minutes * 60_000L
        val log = pauseLog(prefs).filter { it > now - LOG_DAYS * 86_400_000L } + now
        prefs.edit()
            .putLong(KEY_PAUSED, until)
            .putString(KEY_LOG, JSONArray(log).toString())
            .apply()
        return until
    }

    fun resume(prefs: SharedPreferences) {
        prefs.edit().remove(KEY_PAUSED).apply()
    }

    /** Stopt het lopende venster tot het einde ervan. */
    fun stop(prefs: SharedPreferences, now: Long) {
        val active = active(prefs, now) ?: return
        prefs.edit().putLong(KEY_STOPPED, active.end).remove(KEY_PAUSED).apply()
    }

    enum class TagResult { BREAK_REQUESTED, RESUMED, NOT_ACTIVE }

    /**
     * Een tag tijdens het venster, als de gebruiker de tag als pauzeknop
     * gebruikt. Een lopende pauze eindigt meteen. Anders wordt een pauze
     * aangevraagd: de app opent en vraagt hoe lang. Buiten het venster, of met
     * de tag uit, doet dit niets.
     */
    fun toggleFromTag(prefs: SharedPreferences, now: Long): TagResult {
        if (schedule(prefs)?.useTag != true) return TagResult.NOT_ACTIVE
        if (active(prefs, now) == null) return TagResult.NOT_ACTIVE
        if (isPaused(prefs, now)) {
            resume(prefs)
            return TagResult.RESUMED
        }
        // Na "stop for now" zet een tag het venster weer aan.
        if (stoppedUntil(prefs) > now) {
            prefs.edit().remove(KEY_STOPPED).apply()
            return TagResult.RESUMED
        }
        prefs.edit().putLong(KEY_BREAK_REQUEST, now).apply()
        return TagResult.BREAK_REQUESTED
    }

    /** Of er net een pauze is aangevraagd met de tag. Wordt één keer gegeven. */
    fun takeBreakRequest(prefs: SharedPreferences, now: Long): Boolean {
        val at = prefs.getLong(KEY_BREAK_REQUEST, 0L)
        if (at == 0L) return false
        prefs.edit().remove(KEY_BREAK_REQUEST).apply()
        return now - at in 0 until REQUEST_MS && active(prefs, now) != null
    }

    private fun pauseLog(prefs: SharedPreferences): List<Long> {
        val raw = prefs.getString(KEY_LOG, null) ?: return emptyList()
        return try {
            val list = JSONArray(raw)
            (0 until list.length()).map { list.getLong(it) }
        } catch (e: Exception) {
            emptyList()
        }
    }

    fun state(prefs: SharedPreferences, now: Long): Map<String, Any?> {
        val active = active(prefs, now)
        return mapOf(
            "activeStart" to active?.start,
            "activeEnd" to active?.end,
            "pausedUntil" to pausedUntil(prefs).takeIf { it > now },
            "stoppedUntil" to stoppedUntil(prefs).takeIf { it > now },
            "pauses" to pauseLog(prefs),
        )
    }
}
