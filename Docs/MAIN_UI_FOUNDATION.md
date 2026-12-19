# MAFIA ZONE — Main UI foundation

## Design direction
- Home, shop, messenger and profile are designed for a layered 3D/2.5D presentation: separate foreground/background layers, subtle parallax, lighting and shadows authored in Unity.
- The gameplay room remains a dedicated 2D interface.
- All screens share the same Unity Canvas navigation and C# data layer.

## C# components added
- `DepthLayerParallax`: subtle pointer-driven movement for assigned background layers.
- `ScreenPanelController`: reusable panel visibility helper.
- `HomeDashboardView`: displays the local player's name, level and coin balance.
- `ShopItemView`: binds a title, coin price, artwork and selection callback to a shop card.
- `MessengerMessageView`: displays a sender, message and time label.
- `ProfileScreenView`: displays the local profile and avatar.

## Unity Editor wiring required
Create a Canvas for each screen or one shared Canvas with separate panels. Add the relevant scripts to panel objects, then assign Text, Image, Button and RectTransform references in the Inspector. For 2.5D depth, place artwork on separate layers and tune their movement values. Use Unity lights/materials only where the chosen render pipeline supports them.

## Not yet implemented
These view components are UI building blocks, not finished visual screens. Shop purchases, real messaging, authentication, online profiles, payment, voice and multiplayer require trusted backend implementations. The project has not been compiled or run in Unity in this GitHub-only workflow.
