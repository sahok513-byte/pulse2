package com.example.samla

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import android.widget.RemoteViews
import org.json.JSONObject
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import kotlin.math.roundToInt

private data class WidgetStats(
    val points: Int,
    val active: Int,
    val dailyDone: Int,
    val dailyTotal: Int,
)

private data class WidgetLabels(
    val daily: String,
    val points: String,
    val streak: String,
    val active: String,
)

private fun labelsFor(lang: String): WidgetLabels = when (lang) {
    "en" -> WidgetLabels("Daily", "Points", "Streak", "Active")
    "de" -> WidgetLabels("Täglich", "Punkte", "Streak", "Aktiv")
    "uk" -> WidgetLabels("Щоденні", "Бали", "Стрік", "Активно")
    else -> WidgetLabels("Ежедневки", "Баллы", "Стрик", "Активно")
}

private fun weatherIcon(code: Int): String = when (code) {
    0 -> "☀"
    1, 2 -> "⛅"
    3 -> "☁"
    45, 48 -> "🌫"
    51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82 -> "🌧"
    71, 73, 75, 77, 85, 86 -> "❄"
    95, 96, 99 -> "⛈"
    else -> ""
}

private const val WX_PREFS = "pulse_weather"
private const val WX_TTL_MS = 30 * 60 * 1000L

private object WeatherFetcher {
    @Volatile
    private var busy = false

    fun maybeRefresh(context: Context) {
        val prefs = context.getSharedPreferences(WX_PREFS, Context.MODE_PRIVATE)
        val ts = prefs.getLong("ts", 0L)
        if (System.currentTimeMillis() - ts < WX_TTL_MS) return
        if (busy) return
        busy = true
        val appContext = context.applicationContext
        Thread {
            try {
                val geo = URL("https://ipwho.is/").readText()
                val geoJson = JSONObject(geo)
                val lat = geoJson.optDouble("latitude", Double.NaN)
                val lon = geoJson.optDouble("longitude", Double.NaN)
                val city = geoJson.optString("city", "")
                if (!lat.isNaN() && !lon.isNaN() && city.isNotEmpty()) {
                    val url = "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon" +
                        "&current=temperature_2m,weather_code&timezone=auto"
                    val om = JSONObject(URL(url).readText())
                    val cur = om.optJSONObject("current")
                    if (cur != null) {
                        val temp = cur.optDouble("temperature_2m", Double.NaN)
                        val code = cur.optInt("weather_code", -1)
                        if (!temp.isNaN()) {
                            prefs.edit()
                                .putString("city", city)
                                .putString("temp", "${temp.roundToInt()}°")
                                .putInt("code", code)
                                .putLong("ts", System.currentTimeMillis())
                                .apply()
                        }
                    }
                }
            } catch (_: Throwable) {
            } finally {
                busy = false
                appContext.sendBroadcast(
                    Intent(appContext, PulseWidget::class.java).setAction(PulseWidgetBase.ACTION_TICK),
                )
                appContext.sendBroadcast(
                    Intent(appContext, PulseWidgetWide::class.java).setAction(PulseWidgetBase.ACTION_TICK),
                )
                appContext.sendBroadcast(
                    Intent(appContext, PulseWidgetSmall::class.java).setAction(PulseWidgetBase.ACTION_TICK),
                )
            }
        }.start()
    }

    fun weatherLine(context: Context): String {
        val prefs = context.getSharedPreferences(WX_PREFS, Context.MODE_PRIVATE)
        val city = prefs.getString("city", "") ?: ""
        val temp = prefs.getString("temp", "") ?: ""
        val code = prefs.getInt("code", -1)
        if (city.isEmpty() || temp.isEmpty()) return ""
        return "$city ${weatherIcon(code)} $temp".trim()
    }
}

private fun readStats(context: Context): WidgetStats {
    var points = 0
    var active = 0
    var dailyDone = 0
    var dailyTotal = 0
    try {
        val dbFile = context.getDatabasePath("pulse.db")
        if (dbFile.exists()) {
            val db = SQLiteDatabase.openDatabase(
                dbFile.path,
                null,
                SQLiteDatabase.OPEN_READONLY,
            )
            db.rawQuery(
                "SELECT COALESCE(SUM(delta), 0) FROM points_log",
                null,
            ).use { c ->
                if (c.moveToFirst()) points = c.getInt(0)
            }
            db.rawQuery(
                "SELECT COUNT(*) FROM tasks WHERE status IN ('active','paused') AND kind != 'daily'",
                null,
            ).use { c ->
                if (c.moveToFirst()) active = c.getInt(0)
            }
            val cal = Calendar.getInstance()
            cal.set(Calendar.HOUR_OF_DAY, 0)
            cal.set(Calendar.MINUTE, 0)
            cal.set(Calendar.SECOND, 0)
            cal.set(Calendar.MILLISECOND, 0)
            val start = cal.timeInMillis
            db.rawQuery(
                "SELECT COUNT(*) FROM tasks WHERE kind = 'daily' AND created_at >= ?",
                arrayOf(start.toString()),
            ).use { c ->
                if (c.moveToFirst()) dailyTotal = c.getInt(0)
            }
            db.rawQuery(
                "SELECT COUNT(*) FROM tasks WHERE kind = 'daily' AND created_at >= ? AND status = 'done'",
                arrayOf(start.toString()),
            ).use { c ->
                if (c.moveToFirst()) dailyDone = c.getInt(0)
            }
            db.close()
        }
    } catch (_: Throwable) {
    }
    return WidgetStats(points, active, dailyDone, dailyTotal)
}

abstract class PulseWidgetBase(private val layoutRes: Int) : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        WeatherFetcher.maybeRefresh(context)
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val mgr = AppWidgetManager.getInstance(context)
        val ids = mgr.getAppWidgetIds(ComponentName(context, javaClass))
        for (id in ids) {
            updateWidget(context, mgr, id)
        }
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        scheduleTick(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelTick(context)
    }

    private fun tickIntent(context: Context): PendingIntent {
        val intent = Intent(context, javaClass).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun scheduleTick(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.setRepeating(
            AlarmManager.RTC,
            System.currentTimeMillis() + 1000,
            60_000L,
            tickIntent(context),
        )
    }

    private fun cancelTick(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(tickIntent(context))
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
    ) {
        val homePrefs = context.getSharedPreferences(
            "HomeWidgetPreferences",
            Context.MODE_PRIVATE,
        )
        val appPrefs = context.getSharedPreferences(
            "FlutterSharedPreferences",
            Context.MODE_PRIVATE,
        )

        val lang = appPrefs.getString("flutter.app_lang", "ru") ?: "ru"
        val nextShift = homePrefs.getString("next_shift", "—") ?: "—"
        val sleepTime = homePrefs.getString("sleep_time", "") ?: ""

        val now = Date()
        val timeFmt = SimpleDateFormat("HH:mm", Locale.getDefault())
        val dateFmt = SimpleDateFormat("EEEE, d MMMM", Locale(lang))

        val stats = readStats(context)
        val streak = (appPrefs.all["flutter.streak_count"] as? Number)?.toInt() ?: 0
        val labels = labelsFor(lang)

        val views = RemoteViews(context.packageName, layoutRes)
        views.setTextViewText(R.id.widget_time, timeFmt.format(now))
        views.setTextViewText(R.id.widget_date, dateFmt.format(now))
        views.setTextViewText(R.id.widget_next_shift, nextShift)
        views.setTextViewText(R.id.widget_sleep_time, sleepTime)
        views.setTextViewText(R.id.widget_weather, WeatherFetcher.weatherLine(context))
        views.setTextViewText(
            R.id.widget_daily,
            "${labels.daily}: ${stats.dailyDone}/${stats.dailyTotal}",
        )
        views.setTextViewText(R.id.widget_points, "${labels.points}: ${stats.points}")
        views.setTextViewText(R.id.widget_streak, "${labels.streak}: $streak")
        views.setTextViewText(R.id.widget_active, "${labels.active}: ${stats.active}")

        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        if (launchIntent != null) {
            val pending = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    companion object {
        const val ACTION_TICK = "com.example.samla.PULSE_WIDGET_TICK"
    }
}

class PulseWidget : PulseWidgetBase(R.layout.pulse_widget)

class PulseWidgetWide : PulseWidgetBase(R.layout.pulse_widget_wide)

class PulseWidgetSmall : PulseWidgetBase(R.layout.pulse_widget_small)
