# MAFIA ZONE — Design System (Step 2)

This step establishes reusable visual foundations for the Unity UI. It does not create or wire final Unity scenes.

## Visual direction
- Dark charcoal/navy backgrounds.
- Purple as the primary accent, with a brighter purple highlight.
- Restrained crimson for danger or destructive actions.
- High-contrast primary text and muted secondary text.
- Layered surfaces and rounded cards to support a subtle 2.5D feel.

## Added components
- `MafiaZoneDesignTokens`: ScriptableObject palette and layout values.
- `SafeAreaFitter`: keeps mobile UI within the device safe area.
- `UIAnimationDriver`: reusable unscaled-time CanvasGroup fade transitions.

## Scene setup still required in Unity Editor
1. Create a Design Tokens asset from **Assets → Create → MAFIA ZONE → UI → Design Tokens**.
2. Add a root Canvas with Canvas Scaler set to **Scale With Screen Size**.
3. Add a full-screen background and layered decorative images behind the content.
4. Put the main content under a RectTransform with `SafeAreaFitter`.
5. Add CanvasGroup and `UIAnimationDriver` to panels that need fades.
6. Assign palette colors to UI Images and Text components.

## Scope and verification
The files are committed as source code only. No Unity Editor scene wiring, device preview, Android build, or runtime test has been performed in this environment.
