# Flutter specific rules (mostly handled by flutter engine but safe to add)
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Firebase rules (mostly handled by consumer rules, but just in case)
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep models for reflection if any JSON serialization relies on it (common in Flutter plugins)
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Play Core missing classes fix for Flutter Deferred Components
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }
