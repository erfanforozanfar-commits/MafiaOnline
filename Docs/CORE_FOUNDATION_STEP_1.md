# MAFIA ZONE — Core foundation, step 1

## Included
- Persistent Unity application bootstrap with duplicate-instance protection.
- Central ScriptableObject settings for product name, 20-player room limit, frame rate, visual direction and scene names.
- Local profile save/load for offline development using PlayerPrefs.
- Shared runtime profile state with change notifications.
- Service contracts for authentication, rooms, chat and voice.
- Unity Editor validation menu and pre-build checks.
- Backup branch: `backup/before-core-foundation-step1`.

## Important boundaries
- Local profile storage is a development cache, not secure authentication or cloud account storage.
- Service interfaces are contracts only. No live server, multiplayer networking, text chat, voice provider, payments or moderation service is connected.
- Room layout and navigation still need prefabs, Canvas references and scene wiring in Unity Editor.
- Unity compilation and Android APK build have not been verified in this GitHub-only workflow. Validate in Unity Editor before release.

## Visual architecture
- Game room: 2D.
- Home, shop, messenger and profile: 3D/2.5D UI composition.
- Both presentation styles share the same C# core and service contracts.
