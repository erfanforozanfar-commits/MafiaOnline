# Keep Android entry point and Compose-generated metadata stable.
-keep class com.example.mafiaonline.MainActivity { *; }

# Preserve source/line information for readable crash diagnostics.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
