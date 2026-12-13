# Preserve native Android Home Screen Widget provider & background interactivity receivers under R8 release shrinking
-keep class com.app.gita.bhagavad_gita.GitaShlokWidgetProvider { *; }
-keep class es.antonborri.home_widget.** { *; }
