# MAFIA ZONE

**MAFIA ZONE** is an Android Mafia game project being migrated to Unity and C#.

## Main client
- Engine: Unity 6
- Language: C#
- Target platform: Android
- Game presentation: 2D gameplay with 2.5D visual depth, lighting and materials

## Repository components
- `Assets/MAFIA_ZONE/` — Unity client scripts and scenes
- `Packages/` and `ProjectSettings/` — Unity project configuration
- `admin/` — existing web administration panel (retained for compatibility review)
- `cloudflare/` — existing Worker backend
- Firebase rules and configuration references

## Migration status
The legacy Kotlin/Jetpack Compose application source and Gradle Android build definitions have been removed from the main branch. The Flutter/Dart room screen was removed in the previous step. A Unity starter structure is now present.

This repository is **not yet a complete or playable Unity game**. Open it with Unity Hub, allow Unity to initialize the project, create and validate the scenes documented in `Assets/MAFIA_ZONE/Scenes/README.md`, and configure Android Build Profiles before producing an APK.

Existing backend and admin files are intentionally retained until their compatibility and security are reviewed. The old native Android APK workflow has been removed because it did not build a Unity application.

A pre-migration backup is available in the Git branch `backup/before-unity-kotlin-removal`.
