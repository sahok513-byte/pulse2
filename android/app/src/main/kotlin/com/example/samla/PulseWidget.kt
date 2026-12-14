package com.example.samla

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class PulseWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val mgr = AppWidgetManager.getInstance(context)
        val ids = mgr.getAppWidgetIds(ComponentName(context, PulseWidget::class.java))
        for (id in ids) {
            updateWidget(context, mgr, id)
        }
    }

    companion object {
        private fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs: SharedPreferences = context.getSharedPreferences(
                "HomeWidgetPreferences",
                Context.MODE_PRIVATE
            )
            val nextShift = prefs.getString("next_shift", "Завтра: —") ?: "Завтра: —"
            val sleepTime = prefs.getString("sleep_time", "Спать до: —") ?: "Спать до: —"

            val now = Date()
            val timeFmt = SimpleDateFormat("HH:mm", Locale.getDefault())
            val dateFmt = SimpleDateFormat("EEEE, d MMMM", Locale("ru"))

            val views = RemoteViews(context.packageName, R.layout.pulse_widget)
            views.setTextViewText(R.id.widget_time, timeFmt.format(now))
            views.setTextViewText(R.id.widget_date, dateFmt.format(now))
            views.setTextViewText(R.id.widget_next_shift, nextShift)
            views.setTextViewText(R.id.widget_sleep_time, sleepTime)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}