# Jannah Path ProGuard Rules
# Keep Flutter engine classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep model classes
-keep class com.example.quran_widget_app.** { *; }

# OkHttp (used by http package)
-dontwarn okhttp3.**
-dontwarn okio.**

# Geolocator
-keep class com.baseflow.** { *; }

# Flutter local notifications
-keep class com.dexterous.** { *; }

# Play Store deferred components (Flutter engine references these)
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }
