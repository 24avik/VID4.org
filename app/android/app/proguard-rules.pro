# Keep Flutter embedding & engine bridge
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**

# Keep Vid4.org native components, foreground service, and WorkManager worker
-keep class org.vid4.player.** { *; }

# Keep Flutter plugins invoked via reflection / Pigeon / JNI
-keep class io.flutter.plugins.** { *; }
-keep class com.ryanheise.audio_session.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class dev.fluttercommunity.plus.** { *; }
-keep class androidx.datastore.** { *; }
-dontwarn androidx.datastore.**

# Keep media_kit / libmpv JNI callbacks and native helpers
-keep class com.alexmercerind.** { *; }
-dontwarn com.alexmercerind.**

# Keep AndroidX WorkManager constructor reflection
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# Keep SQLite / Drift native library bindings
-keep class eu.simonbinder.** { *; }
-dontwarn eu.simonbinder.**

# Keep common annotations & generics metadata needed by plugins
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Strip verbose debug/trace logging in release builds
-assumenosideeffects class android.util.Log {
    public static int d(...);
    public static int v(...);
}
