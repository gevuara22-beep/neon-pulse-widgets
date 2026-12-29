package com.neonpulse.neon_pulse_widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

class CyberSystemWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val ACTION_POLL_SYSTEM = "com.neonpulse.neon_pulse_widgets.ACTION_POLL_SYSTEM"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_POLL_SYSTEM) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, CyberSystemWidgetProvider::class.java)
            )
            onUpdate(context, manager, ids, HomeWidgetPlugin.getData(context))
        }
    }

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

        val snapshot = SystemTelemetry.readSnapshot(context)
        val launchIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        val pollIntent = PendingIntent.getBroadcast(
            context,
            301,
            Intent(context, CyberSystemWidgetProvider::class.java).apply {
                action = ACTION_POLL_SYSTEM
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_cyber_system).apply {
                setInt(R.id.system_widget_root, "setBackgroundResource", bgRes)
                setOnClickPendingIntent(R.id.system_widget_root, launchIntent)
                setOnClickPendingIntent(R.id.btn_sys_poll, pollIntent)

                setTextColor(R.id.sys_header, primaryColor)
                setTextColor(R.id.btn_sys_poll, primaryColor)
                setTextColor(R.id.sys_bat_val, primaryColor)
                setTextColor(R.id.sys_ram_val, secondaryColor)
                setTextColor(R.id.sys_disk_val, primaryColor)
                setTextColor(R.id.sys_net_val, secondaryColor)

                setTextViewText(R.id.sys_bat_val, "${snapshot.batteryLevel}%")
                setProgressBar(R.id.sys_bat_bar, 100, snapshot.batteryLevel, false)

                setTextViewText(R.id.sys_ram_val, "${snapshot.ramUsedPct}%")
                setProgressBar(R.id.sys_ram_bar, 100, snapshot.ramUsedPct, false)

                setTextViewText(R.id.sys_disk_val, "${snapshot.storageUsedPct}%")
                setProgressBar(R.id.sys_disk_bar, 100, snapshot.storageUsedPct, false)

                setTextViewText(R.id.sys_net_val, snapshot.networkLabel)
                setProgressBar(R.id.sys_net_bar, 100, snapshot.networkStrengthPct, false)

                val chg = if (snapshot.isCharging) "CHARGING" else "DISCHARGING"
                setTextViewText(
                    R.id.sys_footer,
                    String.format(
                        "BAT:%s  RAM:%.1f/%.1fG  DISK:%.0f/%.0fG",
                        chg,
                        snapshot.ramUsedGb,
                        snapshot.ramTotalGb,
                        snapshot.storageUsedGb,
                        snapshot.storageTotalGb
                    )
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
