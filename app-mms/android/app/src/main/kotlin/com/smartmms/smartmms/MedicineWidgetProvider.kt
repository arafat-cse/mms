package com.smartmms.smartmms

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Home screen widget with up to 5 lines. The Flutter app writes the doses of the next two days (and the
 * texts in the app language) into the widget storage; this class only draws them:
 *  - doses that are due now come first (highlighted, with small "Taken" / "Missed" buttons),
 *  - then the next medicines with their time (no buttons yet),
 *  - every line says who, how much and whether before or after the meal,
 *  - taken / missed doses disappear from the list; when nothing is left a green (or red) summary shows.
 *
 * It redraws itself at the time of the next dose (an alarm), so a dose turns "due" on time without
 * anyone opening the widget or the app. The buttons call back into Dart (home_widget background callback).
 */
class MedicineWidgetProvider : HomeWidgetProvider() {

    private class Row(
        val root: Int,
        val time: Int,
        val med: Int,
        val detail: Int,
        val taken: Int,
        val missed: Int,
    )

    private val rows = listOf(
        Row(R.id.row1, R.id.row1_time, R.id.row1_med, R.id.row1_detail, R.id.row1_taken, R.id.row1_missed),
        Row(R.id.row2, R.id.row2_time, R.id.row2_med, R.id.row2_detail, R.id.row2_taken, R.id.row2_missed),
        Row(R.id.row3, R.id.row3_time, R.id.row3_med, R.id.row3_detail, R.id.row3_taken, R.id.row3_missed),
        Row(R.id.row4, R.id.row4_time, R.id.row4_med, R.id.row4_detail, R.id.row4_taken, R.id.row4_missed),
        Row(R.id.row5, R.id.row5_time, R.id.row5_med, R.id.row5_detail, R.id.row5_taken, R.id.row5_missed),
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, render(context, widgetData))
        }
        scheduleNextRedraw(context, widgetData)
    }

    private class WidgetDose(
        val id: Int,
        val medicine: String,
        val detail: String,
        val time: String,
        val at: Long,
        val status: String,
        val confirmedTime: String,
    ) {
        val isOpen get() = status == "due" || status == "pending" || status == "snoozed"
    }

    private fun readDoses(json: String?): List<WidgetDose> {
        if (json.isNullOrEmpty()) return emptyList()
        return try {
            val array = JSONArray(json)
            (0 until array.length()).map { i ->
                val o = array.getJSONObject(i)
                WidgetDose(
                    id = o.optInt("id"),
                    medicine = o.optString("med"),
                    detail = o.optString("detail"),
                    time = o.optString("time"),
                    at = o.optLong("at"),
                    status = o.optString("st"),
                    confirmedTime = o.optString("ct"),
                )
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun readStrings(json: String?): JSONObject =
        try {
            JSONObject(json ?: "{}")
        } catch (e: Exception) {
            JSONObject()
        }

    private fun render(context: Context, data: SharedPreferences): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.medicine_widget)
        val strings = readStrings(data.getString("w_strings", null))
        val lang = data.getString("w_lang", "en") ?: "en"
        val signedIn = data.getString("w_signed_in", "0") == "1"
        fun s(key: String) = strings.optString(key, "")
        fun digits(text: String) = if (lang == "bn") toBangla(text) else text

        // Tapping the widget (not a button) opens the app.
        views.setOnClickPendingIntent(
            R.id.widget_root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        views.setTextViewText(R.id.widget_more, "")
        for (row in rows) views.setViewVisibility(row.root, View.GONE)

        // A plain text line (title row of a message): fills line 1 and 2.
        fun message(first: String, second: String = "") {
            val a = rows[0]
            views.setViewVisibility(a.root, View.VISIBLE)
            views.setInt(a.root, "setBackgroundResource", R.drawable.widget_row_plain)
            views.setTextViewText(a.time, "")
            views.setTextViewText(a.med, first)
            views.setTextViewText(a.detail, second)
            views.setViewVisibility(a.taken, View.GONE)
            views.setViewVisibility(a.missed, View.GONE)
        }

        if (!signedIn) {
            views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
            views.setTextViewText(R.id.widget_title, "SmartMMS")
            message(s("login"))
            return views
        }

        val doses = readDoses(data.getString("w_doses", null))
        val now = System.currentTimeMillis() / 1000
        val open = doses.filter { it.isOpen }.sortedBy { it.at }
        val due = open.filter { it.at <= now }
        val later = open.filter { it.at > now }
        // Only the medicines whose time has come (a taken / missed one is gone); at most 5 lines.
        val list = due.take(rows.size)

        when {
            list.isNotEmpty() -> {
                views.setInt(
                    R.id.widget_root,
                    "setBackgroundResource",
                    if (due.isNotEmpty()) R.drawable.widget_bg_due else R.drawable.widget_bg,
                )
                views.setTextViewText(R.id.widget_title, if (due.isNotEmpty()) s("due") else s("next"))
                val hidden = due.size - list.size
                if (hidden > 0) views.setTextViewText(R.id.widget_more, s("more").replace("{n}", digits(hidden.toString())))

                list.forEachIndexed { i, dose ->
                    val row = rows[i]
                    val isDue = dose.at <= now
                    views.setViewVisibility(row.root, View.VISIBLE)
                    views.setInt(
                        row.root,
                        "setBackgroundResource",
                        if (isDue) R.drawable.widget_row_due else R.drawable.widget_row_plain,
                    )
                    views.setTextViewText(row.time, dose.time)
                    views.setTextViewText(row.med, dose.medicine)
                    views.setTextViewText(row.detail, dose.detail)
                    if (isDue) {
                        views.setViewVisibility(row.taken, View.VISIBLE)
                        views.setViewVisibility(row.missed, View.VISIBLE)
                        views.setTextViewText(row.taken, s("taken"))
                        views.setTextViewText(row.missed, s("missed"))
                        views.setOnClickPendingIntent(row.taken, action(context, "confirm", dose.id))
                        views.setOnClickPendingIntent(row.missed, action(context, "miss", dose.id))
                    } else {
                        views.setViewVisibility(row.taken, View.GONE)
                        views.setViewVisibility(row.missed, View.GONE)
                    }
                }
            }
            later.isNotEmpty() -> {
                views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
                views.setTextViewText(R.id.widget_title, "SmartMMS")
                message(s("none"))
            }
            doses.isNotEmpty() -> {
                val missed = doses.count { it.status == "missed" }
                views.setInt(
                    R.id.widget_root,
                    "setBackgroundResource",
                    if (missed > 0) R.drawable.widget_bg_missed else R.drawable.widget_bg_done,
                )
                views.setTextViewText(R.id.widget_title, "SmartMMS")
                message(
                    s("allDone"),
                    if (missed > 0) s("someMissed").replace("{n}", digits(missed.toString())) else s("good"),
                )
                // The last closed dose, so the family sees whether it was taken (good) or missed.
                val last = doses.filter { !it.isOpen }.maxByOrNull { it.at }
                if (last != null) {
                    val text = if (last.status == "confirmed") {
                        s("lastTaken").replace("{medicine}", last.medicine)
                            .replace("{time}", last.confirmedTime.ifEmpty { last.time })
                    } else {
                        s("lastMissed").replace("{medicine}", last.medicine).replace("{time}", last.time)
                    }
                    val b = rows[1]
                    views.setViewVisibility(b.root, View.VISIBLE)
                    views.setInt(b.root, "setBackgroundResource", R.drawable.widget_row_plain)
                    views.setTextViewText(b.time, "")
                    views.setTextViewText(b.med, "")
                    views.setTextViewText(b.detail, text)
                    views.setViewVisibility(b.taken, View.GONE)
                    views.setViewVisibility(b.missed, View.GONE)
                }
            }
            else -> {
                views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
                views.setTextViewText(R.id.widget_title, "SmartMMS")
                message(s("none"))
            }
        }
        return views
    }

    /**
     * Redraws the widget at the time of the next dose, so it turns "due" (with its buttons) on time
     * without anyone opening it. After the redraw the next alarm is set again.
     */
    private fun scheduleNextRedraw(context: Context, data: SharedPreferences) {
        try {
            val now = System.currentTimeMillis() / 1000
            val next = readDoses(data.getString("w_doses", null))
                .filter { it.isOpen && it.at > now }
                .minOfOrNull { it.at } ?: return

            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, MedicineWidgetProvider::class.java))
            if (ids.isEmpty()) return

            val intent = Intent(context, MedicineWidgetProvider::class.java).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                REDRAW_REQUEST,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val triggerAt = next * 1000 + 1000
            val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()
            if (exact) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pending)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pending)
            }
        } catch (e: Exception) {
            // The widget still redraws on every update; only the on-time redraw is lost.
        }
    }

    /** smartmms://dose?action=confirm|miss&id=N  ->  Dart callback (lib/core/reminders/widget_actions.dart). */
    private fun action(context: Context, action: String, doseId: Int) =
        HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("smartmms://dose?action=$action&id=$doseId"))

    private fun toBangla(text: String): String {
        val bangla = "০১২৩৪৫৬৭৮৯"
        return text.map { if (it in '0'..'9') bangla[it - '0'] else it }.joinToString("")
    }

    private companion object {
        const val REDRAW_REQUEST = 4242
    }
}
