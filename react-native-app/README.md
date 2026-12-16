# Mafia Online — React Native migration

This is a parallel React Native implementation track. The existing Flutter source under `flutter_app/` is intentionally preserved while the migration is developed and verified.

## Stack
- React Native 0.85.3 + React 19.2.3
- TypeScript
- React Navigation 7
- Zustand for client state (to be introduced as features are migrated)
- Supabase JavaScript client (integration to follow)

## Current milestone
The initial UI foundation includes Persian RTL-ready screen content, dark/gold design tokens, shared UI primitives, bottom-tab navigation, and a starter home screen. Placeholder tabs are intentionally not connected to backend services yet.

## Next milestones
1. Add Android native project scaffolding and verify the build.
2. Port authentication and Supabase client configuration without exposing secrets.
3. Migrate rooms, room membership and readiness flows.
4. Migrate match lifecycle and realtime events.
5. Migrate groups, referrals, store, profile and administration features.
6. Add tests and compare feature parity before retiring Flutter.

## Setup
Install Node.js and Android development prerequisites, then run `npm install` and `npm run typecheck`. The Android Gradle project and lockfile will be added/validated in the next migration step.
