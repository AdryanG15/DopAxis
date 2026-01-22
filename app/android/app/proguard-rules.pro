# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# If your project uses WebView with JS, uncomment the following
# and specify the fully qualified class name to the JavaScript interface
# class:
#-keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
#}

# Uncomment this to preserve the line number information for
# debugging stack traces.
#-keepattributes SourceFile,LineNumberTable

# If you keep the line number information, uncomment this to
# hide the original source file name.
#-renamesourcefileattribute SourceFile

# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# In-App Purchase rules
-keep class com.android.billingclient.** { *; }
-keep class com.android.vending.billing.** { *; }

# GetX rules
-keep class com.get.** { *; }
-keep class io.flutter.plugins.** { *; }

# HTTP and JSON rules
-keep class com.google.gson.** { *; }
-keep class retrofit2.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# SharedPreferences rules
-keep class android.content.SharedPreferences { *; }

# QuickAlert rules
-keep class com.quickalert.** { *; }

# DataTable2 rules
-keep class com.tekartik.sqflite.** { *; }

# Markdown rules
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; } 