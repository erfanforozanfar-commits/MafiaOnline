# Mafia Online — Unity / C#

Android client migration on branch `unity-migration`.

## Open in Unity
- Unity 2022.3 LTS
- Open the `UnityProject` folder in Unity Hub.
- Android Build Support (SDK, NDK and OpenJDK) is required to build an APK.
- Packages are declared in `Packages/manifest.json`.

## Implemented foundation
- Runtime screen router and initial purple/dark navigation shell.
- Home, profile, store, game rooms and rankings placeholder screens.
- Unity HTTP JSON client foundation and account/room DTOs.
- Separate .NET 8 C# server domain project.
- Server-side room capacity validation, role assignment, private role storage, phase transitions and vote tallying.

## Still required before production
- Final Persian UI assets, font and polished screens.
- Secure phone OTP authentication and user/profile persistence.
- Authenticated API and real-time transport.
- Persistent room matchmaking and full day/night action flow.
- Server authorization, tie rules, win conditions, audit logs and automated tests.
- Chat, moderation, notifications and selected voice provider.
- Database migrations, deployment, monitoring and security review.
- Successful Unity Android build and device testing.

The Unity client must never decide roles, voting results, eliminations or authoritative game phases. Those operations belong to the server. No production backend, SMS provider, database or voice service is configured yet.

Legacy Kotlin/Jetpack Compose files remain untouched until the Unity replacement is built, tested and verified.