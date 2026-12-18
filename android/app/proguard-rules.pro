# Preserve native Android Home Screen Widget provider & background interactivity receivers under R8 release shrinking
-keep class com.app.gita.bhagavad_gita.GitaShlokWidgetProvider { *; }
-keep class es.antonborri.home_widget.** { *; }

# Preserve flutter_local_notifications models, receivers & Gson generic TypeToken metadata under R8 release minification
-keepattributes Signature, InnerClasses, EnclosingMethod, *Annotation*
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepclassmembers class * extends com.google.gson.reflect.TypeToken { *; }
