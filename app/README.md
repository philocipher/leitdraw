# LeitDraw - Minimal MVP Setup

## What's Implemented (Bare Minimum)

- ✅ Flutter app structure created under `app/`
- ✅ Basic `pubspec.yaml` with minimal dependencies (path_provider, share_plus, collection)
- ✅ Simple `main.dart` with MaterialApp and placeholder DecksScreen
- ✅ Android project configuration (build.gradle, AndroidManifest.xml, MainActivity.kt)
- ✅ `.gitignore` for Flutter/Dart projects

## Current Status

The app has a single screen showing "Welcome to LeitDraw" with a placeholder "New Deck" button.

### Editing behavior

- Undo/Redo in the drawing toolbar only affect freehand drawing (strokes). Text boxes and images are not changed by Undo/Redo.
- The toolbar action "Clear drawing" clears only strokes; it does not delete text boxes or pictures.
- Eraser size is adjustable from the toolbar when Eraser is selected (Small/Medium/Large/XL presets).
 - Pen size is adjustable from the toolbar when Pen is selected (Hairline/Fine/Medium/Bold presets). 
 - Eraser size is adjustable from the toolbar when Eraser is selected (Small/Medium/Large/XL presets).

## To Run

```bash
cd app
flutter pub get
flutter run -d <device>
```

Or connect an Android device/emulator and run from your IDE.

## Next Steps (from tasks.md)

- [ ] T006: Implement data models with JSON
- [ ] T007: File storage with atomic writes  
- [ ] T008: Autosave queue
- [ ] T009-T015: Drawing serialization, scheduler, PNG exporter stubs

This is the absolute bare minimum to verify Flutter setup works. The app will launch but has no functionality yet.
