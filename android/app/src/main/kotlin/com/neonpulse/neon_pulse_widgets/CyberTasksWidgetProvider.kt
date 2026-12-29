package com.neonpulse.neon_pulse_widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class CyberTasksWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val ACTION_TOGGLE_TASK = "com.neonpulse.neon_pulse_widgets.ACTION_TOGGLE_TASK"
        const val EXTRA_TASK_INDEX = "task_index"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_TOGGLE_TASK) {
            val idx = intent.getIntExtra(EXTRA_TASK_INDEX, -1)
            if (idx >= 0) {
                val prefs = HomeWidgetPlugin.getData(context)
                val raw = prefs.getString("tasks_json", null)
                if (!raw.isNullOrEmpty()) {
                    try {
                        val arr = JSONArray(raw)
                        if (idx < arr.length()) {
                            val obj = arr.getJSONObject(idx)
                            obj.put("done", !obj.optBoolean("done", false))
                            var doneCount = 0
                            for (i in 0 until arr.length()) {
                                if (arr.getJSONObject(i).optBoolean("done", false)) doneCount++
                            }
                            val pct = if (arr.length() == 0) 0 else (doneCount * 100) / arr.length()
                            prefs.edit()
                                .putString("tasks_json", arr.toString())
                                .putString("tasks_progress_label", "$doneCount/${arr.length()} مكتمل")
                                .putInt("tasks_progress_pct", pct)
                                .apply()
                        }
                    } catch (_: Exception) {
                    }
                }
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(
                    ComponentName(context, CyberTasksWidgetProvider::class.java)
                )
                onUpdate(context, manager, ids, prefs)
            }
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

        val progressLabel = widgetData.getString("tasks_progress_label", "0/0 مكتمل")
        val progressPct = widgetData.getInt("tasks_progress_pct", 0)
        val habitsSummary = widgetData.getString("habits_summary", "ماء 🔥7  •  قرآن 🔥14  •  مشي 🔥5")
        val quickNote = widgetData.getString("quick_note", "") ?: ""
        val rawTasks = widgetData.getString("tasks_json", "[]") ?: "[]"

        val tasksArray = try {
            JSONArray(rawTasks)
        } catch (_: Exception) {
            JSONArray()
        }

        val rowIds = listOf(R.id.task_row_0, R.id.task_row_1, R.id.task_row_2)
        val chkIds = listOf(R.id.task_chk_0, R.id.task_chk_1, R.id.task_chk_2)
        val txtIds = listOf(R.id.task_txt_0, R.id.task_txt_1, R.id.task_txt_2)
        val launchIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_cyber_tasks).apply {
                setInt(R.id.tasks_widget_root, "setBackgroundResource", bgRes)
                setOnClickPendingIntent(R.id.tasks_widget_root, launchIntent)

                setTextColor(R.id.tasks_header, primaryColor)
                setTextColor(R.id.tasks_progress_label, secondaryColor)
                setTextColor(R.id.habits_summary, primaryColor)

                setTextViewText(R.id.tasks_progress_label, progressLabel)
                setProgressBar(R.id.tasks_progress_bar, 100, progressPct, false)
                setTextViewText(R.id.habits_summary, habitsSummary)
                setTextViewText(
                    R.id.quick_note_text,
                    if (quickNote.isNotBlank()) "ملاحظة: $quickNote" else ""
                )

                for (i in 0..2) {
                    if (i < tasksArray.length()) {
                        val obj = tasksArray.getJSONObject(i)
                        val title = obj.optString("title", "")
                        val done = obj.optBoolean("done", false)
                        setViewVisibility(rowIds[i], View.VISIBLE)
                        setTextViewText(chkIds[i], if (done) "[✓]" else "[ ]")
                        setTextColor(chkIds[i], primaryColor)
                        setTextViewText(txtIds[i], title)
                        setTextColor(
                            txtIds[i],
                            if (done) Color.parseColor("#7D93B2") else Color.parseColor("#E6F7FF")
                        )

                        val toggleIntent = PendingIntent.getBroadcast(
                            context,
                            200 + i,
                            Intent(context, CyberTasksWidgetProvider::class.java).apply {
                                action = ACTION_TOGGLE_TASK
                                putExtra(EXTRA_TASK_INDEX, i)
                            },
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        setOnClickPendingIntent(rowIds[i], toggleIntent)
                    } else {
                        setViewVisibility(rowIds[i], View.GONE)
                    }
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
