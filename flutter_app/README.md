# Mafia Online — Flutter rebuild

This directory is the independent Flutter/Dart implementation track. The existing Android/Kotlin project remains untouched.

## Reference-informed technology direction

- Flutter + Dart: Android application UI and client logic.
- Riverpod: application state and dependency management.
- GoRouter: navigation.
- Supabase: planned authentication, database, storage and server-side policies.
- WebSocket: planned realtime game events.
- LiveKit: planned realtime voice rooms.

The reference APK confirms Flutter runtime libraries and bundled Dart application code. It does not expose the original Dart source, server implementation, or complete network contract. This project therefore recreates the user-facing capabilities independently and does not reuse proprietary code, branding, or artwork.

## Current status

The first scaffold includes a Persian RTL dark theme, app navigation, and starter Home, Rooms, Social and Profile screens. These are not yet connected to a live backend. Room creation, game state, authentication, chat, voice, store, gifts, inbox and admin tools remain planned work.

## Run

From this directory, with Flutter installed:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Supabase and LiveKit credentials must be configured through secure environment/build configuration before their integrations are enabled. Never commit service-role keys or private tokens.
