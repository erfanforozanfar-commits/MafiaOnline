# Mafia Online — Unity / C#

This folder is the new Unity Android client. The migration is being developed on the `unity-migration` branch.

## Initial setup
1. Open this folder with Unity Hub using Unity 2022.3 LTS.
2. Allow Unity Package Manager to resolve the packages in `Packages/manifest.json`.
3. Create the initial scene and add an object with `AppBootstrap` and `ScreenRouter`.
4. Build target: Android.

## Migration status
- [x] Unity project scaffold
- [x] C# app screen model and navigation foundation
- [ ] Rebuild Home, Profile, Store, and Game Rooms UI
- [ ] Add authenticated account flow
- [ ] Connect authoritative game server
- [ ] Add chat and voice integration
- [ ] Validate Android build
- [ ] Remove legacy Kotlin / Jetpack Compose only after replacement is validated

Game roles, voting, and game-state transitions must be validated and enforced by the server; the Unity client is a presentation and input layer.
