########### Flutter ###########
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

########### Annotations ###########
-keepattributes *Annotation*

########### Just Audio ###########
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**

########### Just Audio Background / Audio Service ###########
-keep class com.ryanheise.audio_service.** { *; }
-dontwarn com.ryanheise.audio_service.**

########### ExoPlayer (used by Just Audio) ###########
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn com.google.android.exoplayer2.**

########### AndroidX Media ###########
-keep class androidx.media.** { *; }
-dontwarn androidx.media.**
