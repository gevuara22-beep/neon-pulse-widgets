package com.neonpulse.neon_pulse_widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

class CyberPrayerWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val ACTION_TASBEEH = "com.neonpulse.neon_pulse_widgets.ACTION_TASBEEH"
        const val ACTION_NEXT_ZIKR = "com.neonpulse.neon_pulse_widgets.ACTION_NEXT_ZIKR"

        private val azkarList = listOf(
            "سبحان الله وبحمده، سبحان الله العظيم",
            "الحمد لله حمداً كثيراً طيباً مباركاً فيه",
            "لا إله إلا الله وحده لا شريك له، له الملك وله الحمد",
            "أستغفر الله العظيم وأتوب إليه",
            "اللهم صلِّ وسلم وبارك على نبينا محمد",
            "لا حول ولا قوة إلا بالله العلي العظيم",
            "حسبي الله لا إله إلا هو عليه توكلت"
        )
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val prefs = HomeWidgetPlugin.getData(context)
        when (intent.action) {
            ACTION_TASBEEH -> {
                val current = prefs.getInt("tasbeeh_count", 0)
                val next = if (current >= 33) 1 else current + 1
                prefs.edit().putInt("tasbeeh_count", next).apply()
                triggerRefresh(context)
            }
            ACTION_NEXT_ZIKR -> {
                val currentIdx = prefs.getInt("zikr_index", 0)
                val nextIdx = (currentIdx + 1) % azkarList.size
                prefs.edit()
                    .putInt("zikr_index", nextIdx)
                    .putString("zikr_text", azkarList[nextIdx])
                    .putInt("tasbeeh_count", 0)
                    .apply()
                triggerRefresh(context)
            }
        }
    }

    private fun triggerRefresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, CyberPrayerWidgetProvider::class.java)
        )
        onUpdate(context, manager, ids, HomeWidgetPlugin.getData(context))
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

        val nextName = widgetData.getString("next_prayer_name", "العصر")
        val countdown = widgetData.getString("next_prayer_countdown", "-01:02:18")
        val progress = widgetData.getInt("next_prayer_progress", 65)
        val nextIndex = widgetData.getInt("next_prayer_index", 2)
        val zikrIdx = widgetData.getInt("zikr_index", 0) % azkarList.size
        val zikrText = widgetData.getString("zikr_text", azkarList[zikrIdx])
        val tasbeeh = widgetData.getInt("tasbeeh_count", 0)

        val slotIds = listOf(R.id.slot_p0, R.id.slot_p1, R.id.slot_p2, R.id.slot_p3, R.id.slot_p4)
        val nameIds = listOf(R.id.p0_name, R.id.p1_name, R.id.p2_name, R.id.p3_name, R.id.p4_name)
        val timeIds = listOf(R.id.p0_time, R.id.p1_time, R.id.p2_time, R.id.p3_time, R.id.p4_time)
        val defaultNames = listOf("الفجر", "الظهر", "العصر", "المغرب", "العشاء")
        val defaultTimes = listOf("05:18", "11:56", "15:08", "17:27", "18:57")

        val launchIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        val tasbeehIntent = PendingIntent.getBroadcast(
            context,
            101,
            Intent(context, CyberPrayerWidgetProvider::class.java).apply { action = ACTION_TASBEEH },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val nextZikrIntent = PendingIntent.getBroadcast(
            context,
            102,
            Intent(context, CyberPrayerWidgetProvider::class.java).apply { action = ACTION_NEXT_ZIKR },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_cyber_prayer).apply {
                setInt(R.id.prayer_widget_root, "setBackgroundResource", bgRes)
                setOnClickPendingIntent(R.id.prayer_widget_root, launchIntent)

                setTextColor(R.id.prayer_badge, primaryColor)
                setTextColor(R.id.prayer_next_name, primaryColor)
                setTextColor(R.id.prayer_countdown, secondaryColor)
                setTextColor(R.id.btn_tasbeeh, primaryColor)
                setTextColor(R.id.btn_next_zikr, primaryColor)

                setTextViewText(R.id.prayer_next_name, nextName)
                setTextViewText(R.id.prayer_countdown, countdown)
                setProgressBar(R.id.prayer_progress, 100, progress, false)

                for (i in 0..4) {
                    val pName = widgetData.getString("prayer_${i}_name", defaultNames[i])
                    val pTime = widgetData.getString("prayer_${i}_time", defaultTimes[i])
                    val active = i == nextIndex
                    setInt(
                        slotIds[i],
                        "setBackgroundResource",
                        if (active) R.drawable.bg_cyber_slot_active else R.drawable.bg_cyber_tile
                    )
                    setTextViewText(nameIds[i], pName)
                    setTextViewText(timeIds[i], pTime)
                    setTextColor(
                        nameIds[i],
                        if (active) primaryColor else Color.parseColor("#E6F7FF")
                    )
                    setTextColor(
                        timeIds[i],
                        if (active) primaryColor else Color.parseColor("#7D93B2")
                    )
                }

                setTextViewText(R.id.zikr_text, zikrText)
                setTextViewText(R.id.tasbeeh_count, "العدّاد: $tasbeeh / 33")
                setOnClickPendingIntent(R.id.btn_tasbeeh, tasbeehIntent)
                setOnClickPendingIntent(R.id.btn_next_zikr, nextZikrIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
