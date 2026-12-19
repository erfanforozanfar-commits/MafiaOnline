# MAFIA ZONE profile avatar

The profile UI loads its avatar from this exact Unity resource path:

`Assets/Resources/MafiaZoneProfileAvatar.png`

To use the supplied MAFIA ZONE artwork:
1. Create the `Assets/Resources` folder in the Unity project.
2. Add the provided image there and name it exactly `MafiaZoneProfileAvatar.png`.
3. In Unity, select the image and set Texture Type to **Sprite (2D and UI)**.
4. Attach `ProfileScreen` to an active GameObject in the profile scene.

If the image is not present, the profile panel displays a plain placeholder. The C# script creates a basic 2D profile panel at runtime; it is not yet a complete account/profile system and has not been tested in Unity Editor.
