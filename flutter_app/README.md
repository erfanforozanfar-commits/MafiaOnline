# Mafia Online — Flutter app

This directory contains the parallel Flutter/Dart Android implementation.

## Current status
- Flutter/Dart project source initialized.
- Persian right-to-left home screen prototype.
- Dark purple visual theme.
- UI actions are placeholders; authentication, rooms, chat, voice, database, and backend are not connected yet.

## Build
The Android platform scaffold is generated in CI with Flutter:
```bash
flutter create --platforms=android --org com.mafiaonline .
flutter pub get
flutter build apk --debug
```

Unity source remains in the sibling `../unity` directory and is not modified by this implementation.
