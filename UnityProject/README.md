# MAFIA ZONE — Fresh Unity Project

This is the clean Unity project root for the Android game. It is intentionally isolated from the legacy project files kept elsewhere in this repository.

## Project settings
- Engine: Unity 6 (6000.0.87f1 scaffold; confirm the exact editor version is available in Unity Build Automation before building)
- Language: C#
- Target: Android
- Game room presentation: 2D
- Main app UI: 2.5D visual depth

## First setup in Unity
1. Open this folder as the Unity project root.
2. Allow Unity to resolve packages and import assets.
3. Create `Assets/Scenes/Main.unity`.
4. Add the scene to Android Build Profiles / Scenes in Build.
5. Set the Android package identifier and app icon.
6. Run validation and an Android development build.

No APK has been built or tested by this repository scaffold. Unity Editor or a compatible cloud build service is required for scene authoring and build validation.
