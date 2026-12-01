package com.smartmms.smartmms

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Home screen widget. The Flutter app writes today's doses (and the texts in the app language) into
 * the widget storage; this class only draws them:
 *  - a dose is due now  -> amber card with "Taken" / "Missed" buttons,
 *  - nothing is due yet -> the next medicine and its time,
 *  - all done           -> a green "good" card, or a red one when something was missed,
 *  - the last closed dose is always shown at the bottom ("Good: ... taken at 08:03" / "Missed: ...").
 * "Due now" is decided here from the dose time, so the card turns amber on time even when the app is closed.
 * The buttons call back into Dart (home_widget background callback), which talks to the website.
 */
class MedicineWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, render(context, widgetData))
        }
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

        views.setOnClickPendingIntent(
            R.id.widget_root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        views.setTextViewText(R.id.widget_taken, s("taken"))
        views.setTextViewText(R.id.widget_missed, s("missed"))
        views.setViewVisibility(R.id.widget_buttons, View.GONE)
        views.setViewVisibility(R.id.widget_footer, View.GONE)
        views.setTextViewText(R.id.widget_time, "")
        views.setTextViewText(R.id.widget_detail, "")

        if (!signedIn) {
            views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
            views.setTextViewText(R.id.widget_title, "SmartMMS")
            views.setTextViewText(R.id.widget_medicine, s("login"))
            return views
        }

        val doses = readDoses(data.getString("w_doses", null))
        val now = System.currentTimeMillis() / 1000
        val open = doses.filter { it.isOpen }.sortedBy { it.at }
        val due = open.filter { it.at <= now }

        when {
            due.isNotEmpty() -> {
                val dose = due.first()
                views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg_due)
                views.setTextViewText(R.id.widget_title, s("due"))
                views.setTextViewText(R.id.widget_time, dose.time)
                views.setTextViewText(R.id.widget_medicine, dose.medicine)
                views.setTextViewText(R.id.widget_detail, moreText(dose.detail, due.size - 1, s("more"), ::digits))
                views.setViewVisibility(R.id.widget_buttons, View.VISIBLE)
                views.setOnClickPendingIntent(R.id.widget_taken, action(context, "confirm", dose.id))
                views.setOnClickPendingIntent(R.id.widget_missed, action(context, "miss", dose.id))
            }
            open.isNotEmpty() -> {
                val dose = open.first()
                views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
                views.setTextViewText(R.id.widget_title, s("next"))
                views.setTextViewText(R.id.widget_time, dose.time)
                views.setTextViewText(R.id.widget_medicine, dose.medicine)
                views.setTextViewText(R.id.widget_detail, moreText(dose.detail, open.size - 1, s("more"), ::digits))
            }
            doses.isNotEmpty() -> {
                val missed = doses.count { it.status == "missed" }
                views.setInt(
                    R.id.widget_root,
                    "setBackgroundResource",
                    if (missed > 0) R.drawable.widget_bg_missed else R.drawable.widget_bg_done,
                )
                views.setTextViewText(R.id.widget_title, "SmartMMS")
                views.setTextViewText(R.id.widget_medicine, s("allDone"))
                views.setTextViewText(
                    R.id.widget_detail,
                    if (missed > 0) s("someMissed").replace("{n}", digits(missed.toString())) else s("good"),
                )
            }
            else -> {
                views.setInt(R.id.widget_root, "setBackgroundResource", R.drawable.widget_bg)
                views.setTextViewText(R.id.widget_title, "SmartMMS")
                views.setTextViewText(R.id.widget_medicine, s("none"))
            }
        }

        // The last closed dose: the family sees at once whether it was taken (good) or missed.
        val last = doses.filter { !it.isOpen }.maxByOrNull { it.at }
        if (last != null) {
            val text = if (last.status == "confirmed") {
                s("lastTaken").replace("{medicine}", last.medicine)
                    .replace("{time}", last.confirmedTime.ifEmpty { last.time })
            } else {
                s("lastMissed").replace("{medicine}", last.medicine).replace("{time}", last.time)
            }
            views.setTextViewText(R.id.widget_footer, text)
            views.setViewVisibility(R.id.widget_footer, View.VISIBLE)
        }

        return views
    }

    private fun moreText(detail: String, more: Int, template: String, digits: (String) -> String): String =
        if (more > 0) "$detail  ·  " + template.replace("{n}", digits(more.toString())) else detail

    /** smartmms://dose?action=confirm|miss&id=N  ->  Dart callback (lib/core/reminders/widget_updater.dart). */
    private fun action(context: Context, action: String, doseId: Int) =
        HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("smartmms://dose?action=$action&id=$doseId"))

    private fun toBangla(text: String): String {
        val bangla = "০১২৩৪৫৬৭৮৯"
        return text.map { if (it in '0'..'9') bangla[it - '0'] else it }.joinToString("")
    }
}
