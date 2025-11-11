# Feature Specification: Leitner Drawing Cards

**Feature Branch**: `[001-leitner-drawing-cards]`  
**Created**: 2025-11-10  
**Status**: Draft  
**Input**: User description: "Creative Leitner flashcard system: decks, cards with freehand drawings and rich text on both sides. Vector drawing (pressure, eraser, undo/redo), offline-first, deterministic Leitner scheduling, stats, export/import, PNG export with 1:1 fidelity + metadata. Flutter (Dart)."

## User Scenarios & Testing (mandatory)

### User Story 1 - Create decks and cards quickly (Priority: P1)

A learner creates a deck and adds a new card, adding a title and content. They draw on one side and type text; they flip and add drawing/text on the back. Edits autosave without blocking.

Why this priority: This is the core value path; without it, nothing else matters.

Independent Test: Start app → create deck → add card → draw + type on both sides → verify autosave and editing resilience; all without network.

Acceptance Scenarios:

1. Given the app is fresh-opened, When the user taps "New Deck" and names it, Then a deck appears in the list.
2. Given an existing deck, When the user taps "Add Card", Then a new card opens with front face active.
3. Given the card editor, When the user draws strokes and types text on the front, Then the card autosaves without noticeable lag.
4. Given the card editor, When the user flips to back and adds drawing + text, Then autosave persists both faces separately.

---

### User Story 2 - Practice with Leitner scheduling (Priority: P1)

A learner practices a deck. Cards due today appear in deterministic order by box and due time. The user marks Correct/Incorrect; cards promote/demote accordingly.

Why this priority: Reliable spaced repetition drives learning outcomes.

Independent Test: Seed sample data → start practice → traverse due queue → mark results → verify box transitions and due timestamps updated deterministically.

Acceptance Scenarios:

1. Given due cards exist, When practice starts, Then the first card shown is the earliest-due highest-priority box card.
2. Given a shown card, When the user marks Correct, Then the card promotes one box and next due time is computed per box policy.
3. Given a shown card, When the user marks Incorrect, Then the card demotes and due time is reset per box policy.
4. Given repeated sessions, When reseeding with the same state, Then the due order is identical (deterministic).

---

### User Story 3 - Export PNGs with metadata (Priority: P2)

A learner exports a card or an entire deck as high-resolution PNGs, preserving exact visual fidelity and embedding deck/card/box metadata.

Why this priority: Sharing and reviewing outside the app.

Independent Test: Create a card with drawing + text → export card → verify PNG visually matches on-screen rendering and JSON sidecar metadata is present.

Acceptance Scenarios:

1. Given a card, When the user selects Export → Card (PNG), Then two PNGs are created (front/back) with 1:1 visual fidelity and a JSON sidecar file containing metadata.
2. Given a deck, When the user selects Export → Deck (PNG), Then a folder or archive is created with all card faces and JSON sidecars.
3. Given metadata requirements, When inspecting the exported assets, Then deck name, card ID, and box level are present in the JSON sidecar.

---

### User Story 4 - View progress stats (Priority: P3)

A learner views basic stats: per-box counts, daily reviews, accuracy over time.

Why this priority: Feedback improves motivation and helps plan study.

Independent Test: Seed logs → navigate to stats → verify counts and charts reflect underlying data.

Acceptance Scenarios:

1. Given review logs, When opening the Stats screen, Then per-box counts and daily review totals match logs.
2. Given review outcomes, When filtering by date range, Then accuracy metrics update accordingly.

---

### Edge Cases

- What happens when the device lacks pressure sensing? Fallback to velocity-based or default stroke width.
- How does system handle large drawings (e.g., >500 strokes per face)? Maintain responsiveness by culling/tiling or lazy raster cache.
- Conflict resolution: If autosave collides with rapid flips or app backgrounding, ensure atomic writes and no data loss.
- Export path unavailable (permissions/storage full): Non-blocking error, with retry guidance.

## Requirements (mandatory)

### Functional Requirements

- FR-001: Users MUST create, rename, and delete decks; add, duplicate, and delete cards.
- FR-002: Each card face MUST support vector freehand drawing (color, width, alpha, timestamp, pressure), text boxes with rich text (basic styles, font scaling), and image attachments with drag-and-drop positioning.
- FR-002a: Users MUST be able to change the drawing and text color from a unified color palette and the eraser tool MUST use a rubber/eraser icon for clarity.
- FR-002b: Users MUST be able to attach images from the device gallery and reposition them via drag-and-drop on both card faces.
- FR-003: The drawing pipeline MUST support eraser, undo/redo stacks per face with depth ≥ 50 operations.
- FR-004: All edits MUST autosave locally for both faces with ≤ 100 ms perceived latency and MUST NOT block UI interactions.
- FR-005: Practice flow MUST use a deterministic Leitner box model with explicit promotion/demotion and due-time logic.
- FR-006: Due queue ordering MUST be deterministic: by due timestamp, then box priority, then stable tiebreaker (e.g., creation time+ID).
- FR-007: Export PNG MUST preserve 1:1 on-screen visual fidelity for each face and include deck name, card ID, and box level via a JSON sidecar file.
- FR-008: Import decks/cards MUST reconstruct faces and scheduling state from JSON (primary) and optional binary blobs.
- FR-009: The app MUST be fully offline-first; no network calls are performed without explicit user export/share actions.
- FR-010: Accessibility MUST support TalkBack labels, font scaling, and sufficient color contrast.
- FR-011: Performance goals: 60 fps drawing interactions; cold start to first interactive screen < 150 ms; flip animation fluidity matching 60 fps.
- FR-012: Testing: Provide unit tests for Leitner scheduling, drawing serialization, and PNG export correctness (visual hash comparison on known fixtures), plus widget tests for create/edit/review flows.
- FR-013: Data persistence MUST be atomic for scheduling and content updates to avoid partial writes.
- FR-014: PNG exports for entire decks MUST support batch naming schema and optional zip packaging.

Decisions resolving prior clarifications (minimizing complexity):

- Metadata container: Use JSON sidecar as the single source of truth (no EXIF embedding).
- Export resolution: 1:1 device pixels (no scaling UI); may expand later if needed.
- Export destination UX: Export to app-private folder by default and present the share sheet for user actions.

### Key Entities (include if feature involves data)

- Deck: id, name, createdAt, updatedAt, description?, cardCount (derived), stats (derived)
- Card: id, deckId, createdAt, updatedAt, front: CardFace, back: CardFace, currentBox, lastReviewedAt, dueAt
- CardFace: strokes: [Stroke], textBlocks: [TextBlock], thumbHash? (for fast previews), version
- Stroke: id, points: [Point], colorRGBA, width, alpha, pressure[optional per point], tool (pen/eraser), startedAt, endedAt
- TextBlock: id, text, style (font, weight, size, color), rect (x,y,w,h), align, z
- LeitnerBox: level, name, reviewInterval, priority
- ScheduleEntry: cardId, prevBox, nextBox, action (promote/demote/hold), ts, dueAt
- ReviewLog: cardId, ts, outcome, prevBox, nextBox, sessionId

Serialization: All entities MUST serialize to JSON (for portability) and support a compact binary form for local storage; binary format MAY be a length-prefixed byte stream that preserves ordering and types.

## Success Criteria (mandatory)

### Measurable Outcomes

- SC-001: 95% of users can create a deck and a two-sided card (drawing + text) in under 2 minutes without guidance.
- SC-002: Drawing stays at 60 fps during typical use (≤ 500 strokes per face); perceived input-to-render latency under 16 ms.
- SC-003: Cold start to first interactive screen < 150 ms on baseline device; autosave perceived latency ≤ 100 ms.
- SC-004: Leitner practice produces identical due ordering when seeded with the same state across runs; 100% deterministic in tests.
- SC-005: Exported PNGs visually match on-screen cards within a tolerance of a perceptual hash distance ≤ 2 on known fixtures; metadata present and correct for 100% of exported faces.
- SC-006: Accessibility audits pass for TalkBack labels, font scaling to 200%, and contrast ratios ≥ WCAG AA.
- SC-007: 0 data loss incidents in forced-close/backgrounding stress tests (autosave + atomic writes).

## Assumptions

- Flutter (Dart) is the chosen stack per user request; a minor governance note will reconcile with constitution’s Android defaults.
- Baseline device refers to a mid-range Android device released ~3 years ago.
- JSON is the canonical interchange format; binary is used for local efficiency.
