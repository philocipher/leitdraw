# Quickstart: Leitner Drawing Cards (Flutter on Android)

## Prerequisites
- Flutter SDK installed and on PATH
- Android SDK/AVD or device connected

## Project layout (planned)
- App code under `app/`
- Specs under `specs/001-leitner-drawing-cards/`

## Run (after app scaffold)
- flutter pub get
- flutter test
- flutter run -d android

## Perf checks
- Drawing: drag quickly across canvas → no visible lag (target 60 fps)
- Startup: cold start to first interactive screen < 150 ms (approx by log stamp)
- Autosave: edits persist with no visible jank; re-open app shows latest edits

## Export test
- Create one card with drawing+text → Export → verify two PNGs and one JSON sidecar in app-private folder; share via share sheet.

## Determinism test
- Seed due cards → start practice twice → order matches; unit tests verify ordering snapshot.
