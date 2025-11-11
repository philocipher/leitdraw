# LeitDraw - Creative Leitner Flashcard App

A Flutter-based Android app for creating and practicing flashcards with drawings and text using the Leitner spaced repetition system.

## Features Implemented

### ✅ Basic Features (MVP)
- **Deck Management**: Create, view, and delete decks
- **Card Creation**: Add cards to decks with front and back sides
- **Drawing Canvas**: Freehand drawing with pen and eraser tools
- **Undo/Redo**: Up to 50 levels of undo/redo for drawing
- **Text Blocks**: Add and edit text on both sides of cards
- **Card Flipping**: Flip between front and back sides in editor
- **Leitner Scheduling**: 5-box spaced repetition system (0d, 1d, 3d, 7d, 21d intervals)
- **Practice Mode**: Review due cards with correct/incorrect feedback
- **Auto-save**: Cards automatically save after 100ms of inactivity
- **Persistent Storage**: All data stored locally in JSON files

## Quick Start

### Prerequisites
- Flutter SDK installed (stable channel)
- Android emulator or physical device

### Running the App

```powershell
# Navigate to the app directory
cd app

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### Project Structure

```
app/
├── lib/
│   ├── main.dart                   # App entry point
│   ├── data/
│   │   ├── models/                 # Data models (Deck, Card, etc.)
│   │   ├── storage/                # File storage layer
│   │   └── repo/                   # Repository layer
│   ├── features/
│   │   ├── drawing/                # Drawing canvas widget
│   │   └── leitner/                # Scheduler logic
│   └── ui/
│       └── screens/                # UI screens
│           ├── decks_screen.dart       # Deck list
│           ├── deck_detail_screen.dart # Card list
│           ├── editor_screen.dart      # Card editor
│           └── practice_screen.dart    # Practice mode
└── test/                           # Tests
```

## Usage

### Creating a Deck
1. Launch the app
2. Tap the **+** button on the Decks screen
3. Enter a deck name
4. Tap **Create**

### Adding Cards
1. Open a deck
2. Tap the **+** button
3. Draw or add text on the front side
4. Tap the **flip** icon to edit the back side
5. Card auto-saves every 100ms

### Drawing Tools
- **Pen** (✏️): Draw with black pen
- **Eraser** (🧹): Erase strokes
- **Undo** (↶): Undo last stroke
- **Redo** (↷): Redo undone stroke
- **Clear** (🗑️): Clear all strokes

### Adding Text
1. In the editor, tap the **text** icon (T)
2. Tap the text block to edit
3. Enter your text
4. Tap **Save**

### Practicing Cards
1. Open a deck with due cards (shown with badge)
2. Tap the **practice** icon (🎓)
3. Tap the card to flip and see the back
4. Tap **Correct** ✓ to promote the card (moves to next box)
5. Tap **Incorrect** ✗ to reset the card (back to box 1)

### Leitner System
- **Box 1**: Due immediately
- **Box 2**: Due after 1 day
- **Box 3**: Due after 3 days
- **Box 4**: Due after 7 days
- **Box 5**: Due after 21 days

Cards move up one box when answered correctly, or reset to box 1 when incorrect.

## Testing

```powershell
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## Performance Targets

Based on the constitution (`.specify/memory/constitution.md`):
- Drawing: 60 FPS
- Cold start: < 150ms
- Auto-save: ≤ 100ms
- Card flip/render: < 50ms

## Next Steps

See `specs/001-leitner-drawing-cards/tasks.md` for remaining tasks:
- [ ] PNG export with JSON sidecar (US3)
- [ ] Statistics screen (US4)
- [ ] Unit tests for scheduler and serialization
- [ ] Widget tests for UI components
- [ ] Accessibility improvements
- [ ] Performance validation

## Constitution

This project follows the LeitDraw Constitution v1.0.0:
1. **Performance First**: 60fps drawing, <150ms cold start
2. **Creative Flashcards**: Freehand drawings + rich text
3. **Deterministic Scheduling**: Leitner system with predictable ordering
4. **Test-Driven**: All features have tests
5. **Privacy & Offline**: Files-only, no cloud, no telemetry

See `.specify/memory/constitution.md` for full details.

## License

Private project - No license specified
