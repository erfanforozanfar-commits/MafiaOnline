# MAFIA ZONE — Unity project foundation

## Visual direction
- Game rooms: 2D layout, up to 20 player seats, chat and game controls.
- Home, shop, messenger and profile: 3D/2.5D presentation using layered panels, lighting, shadows, depth and restrained animation.
- Android is the first target.

## Code foundation added
- `AppSection`: shared section identifiers.
- `AppNavigationController`: connects assigned screen panels and navigation buttons.
- `RoomSeatLayout2D`: generates a 2D ring of 4–20 seats from an Inspector-assigned prefab.
- `PlayerProfileData`: common player profile model.
- `IGameBackend`: contract for profile and room services.

## Unity Editor setup still required
1. Open this repository with the Unity Editor version listed in ProjectSettings/ProjectVersion.txt.
2. Allow Unity Package Manager to install packages.
3. Create a Canvas and six screen panels; attach AppNavigationController and assign its references.
4. Create a room seat prefab (RectTransform with Image) and assign it to RoomSeatLayout2D.
5. Create scenes, prefabs, animations, lighting and materials in the Editor.
6. Configure Android Player Settings and test on a device.

## Important implementation status
These files establish the first code and architecture layer. They do not yet provide a complete game, production backend, real-time multiplayer, voice, payment flow, or a tested Android build. Online services must be implemented and security-reviewed before release. Never put server secrets in the Unity client.
