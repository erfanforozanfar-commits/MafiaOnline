# MAFIA ZONE — Unity Migration

## Target
- Engine: Unity 6 (6000.0.23f1 baseline)
- Language: C#
- Platform: Android
- Visual direction: 2D gameplay with 2.5D backgrounds, lighting, shadows and materials.

## Migration status
- Legacy Kotlin/Jetpack Compose source files and Gradle Android build definitions removed from `main`.
- Flutter/Dart room screen removed in the previous migration step.
- Unity project skeleton added under `Assets/`, `Packages/` and `ProjectSettings/`.
- Existing web admin panel and Cloudflare/Firebase service files are retained for separate compatibility review.
- Existing Android image resources are retained as reference assets until reviewed and imported into Unity where appropriate.

## Important
This is a starter Unity project structure, not a finished playable game. Open the repository folder in Unity Hub, let Unity generate its local project files, create the scenes listed in `Assets/MAFIA_ZONE/Scenes/README.md`, then configure Android Build Profiles. The old Gradle APK workflow was removed because it built the native Kotlin app, not a Unity export.

## Backups
The pre-migration source is preserved in Git branch `backup/before-unity-kotlin-removal`.
