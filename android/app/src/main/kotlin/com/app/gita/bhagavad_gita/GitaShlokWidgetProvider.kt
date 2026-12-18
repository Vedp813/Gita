package com.app.gita.bhagavad_gita

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class GitaShlokWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, widgetId, widgetData)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        val widgetData =
            context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        updateWidget(context, appWidgetManager, appWidgetId, widgetData)
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        widgetData: SharedPreferences
    ) {
        val views = RemoteViews(context.packageName, R.layout.gita_shlok_widget_layout)

        val shlokId = widgetData.getString("gita_shlok_id", "2.47") ?: "2.47"
        val chapterTitle =
            widgetData.getString("gita_shlok_chapter_title", "Sankhya Yoga") ?: "Sankhya Yoga"
        val speaker =
            widgetData.getString("gita_shlok_speaker", "Lord Krishna") ?: "Lord Krishna"
        val sanskrit = widgetData.getString(
            "gita_shlok_sanskrit",
            "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन |"
        ) ?: ""
        val translation = widgetData.getString(
            "gita_shlok_translation",
            "You have a right to perform your prescribed duty, but you are not entitled to the fruits of action."
        ) ?: ""
        val streakCount = maxOf(1, widgetData.getInt("gita_streak_count", 1))
        val bgHex = widgetData.getString("gita_widget_bg_hex", "#0F211B") ?: "#0F211B"
        val accentHex = widgetData.getString("gita_widget_accent_hex", "#E6C184") ?: "#E6C184"
        val textHex = widgetData.getString("gita_widget_text_hex", "#F2F6F2") ?: "#F2F6F2"

        val bgColor = try {
            Color.parseColor(bgHex)
        } catch (_: Exception) {
            Color.parseColor("#0F211B")
        }
        val accentColor = try {
            Color.parseColor(accentHex)
        } catch (_: Exception) {
            Color.parseColor("#E6C184")
        }
        val textColor = try {
            Color.parseColor(textHex)
        } catch (_: Exception) {
            Color.parseColor("#F2F6F2")
        }
        val isLightBg = Color.luminance(bgColor) > 0.5f
        val mutedColor =
            if (isLightBg) Color.parseColor("#7A6555") else Color.parseColor("#9DB0A7")
        val streakTextColor =
            if (isLightBg) Color.parseColor("#B45309") else Color.parseColor("#FDE68A")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColorStateList(
                R.id.gita_widget_root,
                "setBackgroundTintList",
                ColorStateList.valueOf(bgColor)
            )
        } else {
            views.setInt(R.id.gita_widget_root, "setBackgroundColor", bgColor)
        }

        val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
        val minWidthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
        val minHeightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 120)
        val isCompact = minWidthDp < 195 || minHeightDp < 110
        val isLarge = minHeightDp >= 185

        views.setTextViewText(R.id.widget_streak_badge, "🔥 $streakCount")
        views.setTextColor(R.id.widget_streak_badge, streakTextColor)
        views.setTextViewText(R.id.widget_verse_badge, "BG $shlokId")
        views.setTextColor(R.id.widget_verse_badge, accentColor)
        views.setTextViewText(R.id.widget_chapter_title, "")

        if (isCompact) {
            views.setViewVisibility(R.id.widget_verse_badge, View.GONE)
            views.setViewVisibility(R.id.widget_sanskrit_text, View.GONE)
            views.setViewVisibility(R.id.widget_footer, View.VISIBLE)
            views.setTextViewText(R.id.widget_footer, "BG $shlokId")
            views.setInt(R.id.widget_translation_text, "setMaxLines", 4)
        } else {
            views.setViewVisibility(R.id.widget_verse_badge, View.VISIBLE)
            views.setViewVisibility(R.id.widget_footer, View.VISIBLE)
            views.setTextViewText(R.id.widget_footer, "$chapterTitle · $speaker")

            if (isLarge && sanskrit.isNotBlank()) {
                views.setViewVisibility(R.id.widget_sanskrit_text, View.VISIBLE)
                views.setInt(R.id.widget_sanskrit_text, "setMaxLines", 3)
                views.setTextViewText(R.id.widget_sanskrit_text, sanskrit)
            } else {
                views.setViewVisibility(R.id.widget_sanskrit_text, View.GONE)
            }
            views.setInt(R.id.widget_translation_text, "setMaxLines", if (isLarge) 8 else 4)
        }

        views.setTextColor(R.id.widget_chapter_title, mutedColor)
        views.setTextColor(R.id.widget_footer, mutedColor)
        views.setTextColor(R.id.widget_sanskrit_text, accentColor)
        views.setTextColor(R.id.widget_next_btn, accentColor)
        views.setTextColor(R.id.widget_translation_text, textColor)
        views.setTextViewText(R.id.widget_translation_text, translation)

        // Tap card -> launch Bhagavad Gita app straight to this shlok
        val launchPendingIntent = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("gita://shlok?id=$shlokId")
        )
        views.setOnClickPendingIntent(R.id.gita_widget_root, launchPendingIntent)

        // Tap → button -> flip to the next shlok in background without opening app
        val nextPendingIntent = HomeWidgetBackgroundIntent.getBroadcast(
            context,
            Uri.parse("gita://next")
        )
        views.setOnClickPendingIntent(R.id.widget_next_btn, nextPendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
