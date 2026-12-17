# Panco APK technical baseline and Mafia Online adaptation

This document records package-level evidence from the supplied Panco APK. It is an implementation reference, not a claim that Panco's proprietary source code or backend has been recovered.

## Observed JavaScript package versions

The APK's `assets/modules.json` identifies React Native 0.85.3, React 19.2.3, Redux 5.0.1, React Redux 9.2.0, Redux Saga 1.4.3, Axios 1.16.0, AsyncStorage 2.2.0, Reanimated 4.3.1, Worklets 0.8.3, SVG 15.15.4, Lottie 7.3.6, WebView 13.16.1, WebRTC 124.0.6 and OpenVidu adapter 2.29.1, among many other modules.

The APK also contains Hermes native libraries, JSI, and React Native native modules. Its Android package namespace includes `me.panco.app`.

## Mafia Online implementation strategy

Mafia Online remains on React Native 0.89.0. We are adapting selected architectural capabilities with versions chosen for the target project, rather than copying the APK's binary, proprietary code, app identity, or private services.

### Added foundation in this phase

- Redux + React Redux for predictable application state.
- Redux Saga for future asynchronous feature workflows.
- AsyncStorage for non-secret local preferences and session-token persistence.
- Axios client with timeout and optional bearer-token injection.
- Reanimated + Worklets, SVG, Lottie, WebView and Linear Gradient dependencies.

### Not yet implemented

- Authentication and real backend endpoints.
- WebRTC/OpenVidu calling and live audio rooms.
- Push notifications, payment processing, analytics and advertising integrations.
- Panco-specific business logic, assets, APIs, or server behavior.

Native modules are added only when a Mafia Online feature requires them and after compatibility/build verification on React Native 0.89.
