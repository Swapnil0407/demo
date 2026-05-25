# TensorFlow Lite GPU delegate
-dontwarn org.tensorflow.lite.gpu.GpuDelegateFactory$Options
-dontwarn org.tensorflow.lite.gpu.GpuDelegate

# Keep TFLite classes
-keep class org.tensorflow.lite.** { *; }
-dontwarn org.tensorflow.lite.**
