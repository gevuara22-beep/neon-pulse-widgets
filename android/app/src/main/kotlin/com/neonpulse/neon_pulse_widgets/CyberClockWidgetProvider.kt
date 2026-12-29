package com.neonpulse.neon_pulse_widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class CyberClockWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val themeKey = widgetData.getString("theme_key", "cyan")
        val primaryColor = SystemTelemetry.primaryColorForTheme(themeKey)
        val secondaryColor = SystemTelemetry.secondaryColorForTheme(themeKey)
        val bgRes = SystemTelemetry.backgroundDrawableForTheme(themeKey)

        val hijri = widgetData.getString("hijri_date", "الثلاثاء، 19 رجب 1448 هـ")
        val greg = widgetData.getString("greg_date", "29 ديسمبر 2026")
        val city = widgetData.getString("weather_city", "الرياض")
        val temp = widgetData.getInt("weather_temp", 23)
        val icon = widgetData.getString("weather_icon", "☀")
        val cond = widgetData.getString("weather_cond", "سماء صافية")
        val snapshot = SystemTelemetry.readSnapshot(context)
        val launchIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_cyber_clock).apply {
                setInt(R.id.clock_widget_root, "setBackgroundResource", bgRes)
                setOnClickPendingIntent(R.id.clock_widget_root, launchIntent)

                setTextColor(R.id.clock_time, primaryColor)
                setTextColor(R.id.clock_bat_label, primaryColor)
                setTextColor(R.id.weather_city, secondaryColor)

                setTextViewText(R.id.clock_hijri, hijri)
                setTextViewText(R.id.clock_greg, greg)
                setTextViewText(R.id.weather_city, city)
                setTextViewText(R.id.weather_temp, "$icon $temp°")
                setTextViewText(R.id.weather_cond, cond)

                val chgLabel = if (snapshot.isCharging) "CHG" else "DIS"
                setProgressBar(R.id.clock_bat_bar, 100, snapshot.batteryLevel, false)
                setTextViewText(R.id.clock_bat_text, "${snapshot.batteryLevel}% $chgLabel")
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
