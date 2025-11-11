---

description: "Task list for Leitner Drawing Cards (Flutter on Android)"
---

# Tasks: Leitner Drawing Cards

**Input**: Design documents from `/specs/001-leitner-drawing-cards/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: Included for core logic per constitution (scheduler, serialization, PNG export) and minimal widget flow.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Mobile (Flutter)**: `app/lib/` for source, `app/test/` for tests

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Create Flutter app structure under `app/` (lib/, test/, android/) — app/
- [x] T002 Initialize `pubspec.yaml` with dependencies (path_provider, share_plus, collection) — app/pubspec.yaml
- [x] T003 [P] Add analysis options and lints — app/analysis_options.yaml
- [x] T004 [P] Create base entry point and routes — app/lib/main.dart
- [ ] T005 Create base theme and constants — app/lib/core/constants.dart

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

- [ ] T006 Implement data models with JSON (Deck, Card, CardFace, Stroke, TextBlock, LeitnerBox, ReviewLog, ScheduleEntry) — app/lib/data/models/*.dart
- [ ] T007 Implement file storage with atomic writes (temp → rename) — app/lib/data/storage/file_store.dart
- [ ] T008 [P] Implement autosave queue (debounce writes; background safe) — app/lib/data/storage/autosave_queue.dart
- [ ] T009 [P] Implement drawing serialization utilities — app/lib/features/drawing/serialization.dart
- [ ] T010 [P] Write failing unit tests for deterministic scheduler — app/test/unit/scheduler_test.dart
- [ ] T011 Implement Leitner scheduler to pass tests — app/lib/features/leitner/scheduler.dart
- [ ] T012 [P] Write failing unit tests for JSON roundtrip of drawing/text — app/test/unit/serialization_test.dart
- [ ] T013 Implement JSON roundtrip for models — app/lib/data/models/*.dart
- [ ] T014 Implement PNG exporter stub with RepaintBoundary capture — app/lib/features/export/png_exporter.dart
- [ ] T015 Implement JSON sidecar writer for metadata — app/lib/features/export/metadata_sidecar.dart

**Checkpoint**: Foundation ready — repositories and UI can now be wired in stories

---

## Phase 3: User Story 1 — Create decks and cards quickly (Priority: P1) 🎯 MVP

**Goal**: Create deck, add card, draw+type on both sides, autosave without blocking

**Independent Test**: Start app → create deck → add card → draw + type on both sides → verify autosave and offline behavior

### Tests for User Story 1 (core minimal)

- [ ] T016 [P] [US1] Widget test: create deck, add card, edit front/back, verify autosave — app/test/widget/create_edit_review_test.dart

### Implementation for User Story 1

- [ ] T017 [P] [US1] Implement Deck repository (CRUD) — app/lib/data/repo/deck_repo.dart
- [ ] T018 [P] [US1] Implement Card repository (CRUD) — app/lib/data/repo/card_repo.dart
- [ ] T019 [P] [US1] Implement canvas drawing widget (pen/eraser/undo/redo) — app/lib/features/drawing/canvas_widget.dart
- [ ] T019a [US1] Add unified color picker for drawing tools and text blocks — app/lib/features/drawing/canvas_widget.dart & app/lib/ui/screens/editor_screen.dart
- [ ] T019b [US1] Update eraser icon to rubber/eraser icon — app/lib/features/drawing/canvas_widget.dart
- [ ] T019c [US1] Add image attachment support with drag-and-drop positioning — app/lib/ui/screens/editor_screen.dart & app/lib/data/models/card.dart
- [ ] T020 [P] [US1] Implement drawing tools and state — app/lib/features/drawing/tools.dart
- [ ] T021 [US1] Build Editor screen (front/back, text boxes, flip, autosave) — app/lib/ui/screens/editor_screen.dart
- [ ] T022 [US1] Wire autosave queue into Editor screen — app/lib/ui/screens/editor_screen.dart
- [ ] T023 [US1] Build Decks screen (list, New Deck, Add Card) — app/lib/ui/screens/decks_screen.dart
- [ ] T024 [US1] Add navigation routes (Decks ↔ Editor) — app/lib/main.dart
- [ ] T025 [US1] Add non-sensitive structured logging (events only) — app/lib/core/utils.dart

**Checkpoint**: User Story 1 independently functional and testable offline

---

## Phase 4: User Story 2 — Practice with Leitner scheduling (Priority: P1)

**Goal**: Show due cards deterministically; correct promotes, incorrect demotes; update due times

**Independent Test**: Seed data → start practice → traverse due queue → mark Correct/Incorrect → verify transitions & due timestamps

### Tests for User Story 2 (core minimal)

- [ ] T026 [P] [US2] Extend unit tests with ordering snapshot for due queue — app/test/unit/scheduler_test.dart

### Implementation for User Story 2

- [ ] T027 [US2] Implement due queue (ordering by dueAt, box priority, createdAt, id) — app/lib/features/leitner/due_queue.dart
- [ ] T028 [US2] Build Practice screen (card view, flip, Correct/Incorrect) — app/lib/ui/screens/practice_screen.dart
- [ ] T029 [US2] Wire SubmitReview flow (update box, dueAt, log) — app/lib/data/repo/schedule_repo.dart

**Checkpoint**: Practice flow works deterministically; tests pass

---

## Phase 5: User Story 3 — Export PNGs with metadata (Priority: P2)

**Goal**: Export card or deck as PNGs (front/back) with JSON sidecar metadata; share via sheet

**Independent Test**: Create card → export → verify PNGs match on-screen and JSON sidecar contains deck name, card ID, box level

### Tests for User Story 3 (core minimal)

- [ ] T030 [P] [US3] Unit test for PNG export correctness via perceptual hash — app/test/unit/png_export_test.dart

### Implementation for User Story 3

- [ ] T031 [US3] Implement capture and composite per face; write PNG to app-private folder — app/lib/features/export/png_exporter.dart
- [ ] T032 [US3] Implement JSON sidecar writing — app/lib/features/export/metadata_sidecar.dart
- [ ] T033 [US3] Add Export actions (Card, Deck) and share sheet — app/lib/ui/screens/editor_screen.dart

**Checkpoint**: Exports produce 2 PNGs + 1 JSON sidecar per card; share sheet opens

---

## Phase 6: User Story 4 — View progress stats (Priority: P3)

**Goal**: Show per-box counts, daily reviews, accuracy over time

**Independent Test**: Seed logs → open Stats → counts and charts match logs

### Implementation for User Story 4

- [ ] T034 [P] [US4] Implement stats service (per-box counts, daily totals, accuracy) — app/lib/features/stats/stats_service.dart
- [ ] T035 [US4] Build Stats screen — app/lib/ui/screens/stats_screen.dart
- [ ] T036 [US4] Integrate logs into stats service — app/lib/data/models/log.dart

**Checkpoint**: Stats reflect review logs accurately

---

## Phase N: Polish & Cross-Cutting Concerns

- [ ] T037 [P] Add perf smoke test (startup timestamp, simple frame budget) — app/test/widget/perf_smoke_test.dart
- [ ] T038 Verify accessibility (TalkBack labels, font scaling, contrast) — app/lib/ui/screens/*.dart
- [ ] T039 [P] Documentation updates in quickstart.md — specs/001-leitner-drawing-cards/quickstart.md
- [ ] T040 Code cleanup and remove TODOs — app/lib/**/*.dart

---

## Dependencies & Execution Order

### Phase Dependencies
- Setup (Phase 1): No dependencies
- Foundational (Phase 2): Depends on Setup completion — BLOCKS all stories
- User Stories (Phases 3–6): Depend on Foundational; implement independently in priority order
- Polish (Final): After desired user stories complete

### User Story Dependencies
- US1 (P1): No dependencies beyond Foundational
- US2 (P1): Depends on scheduler/due queue from Foundational; independent of US1 content
- US3 (P2): Depends on Editor rendering and exporter stubs; independent of US2
- US4 (P3): Depends on ReviewLog generation; independent of exports

### Within Each User Story
- Tests (if included) MUST be written and FAIL before implementation
- Models → services/repos → UI → integration wiring

### Parallel Opportunities
- Foundational tasks marked [P]: autosave_queue, serialization, test scaffolds
- US1 tasks marked [P]: repositories, canvas widget, tools can proceed in parallel
- US2 and US3 have independent [P] test tasks

---

## Parallel Example: User Story 1

- T017 [P] [US1] Implement Deck repository — app/lib/data/repo/deck_repo.dart
- T018 [P] [US1] Implement Card repository — app/lib/data/repo/card_repo.dart
- T019 [P] [US1] Implement canvas drawing widget — app/lib/features/drawing/canvas_widget.dart
- T020 [P] [US1] Implement drawing tools and state — app/lib/features/drawing/tools.dart

---

## Implementation Strategy

### MVP First (User Story 1 Only)
1. Complete Setup + Foundational
2. Implement US1 (Editor + Decks + autosave)
3. Run widget test and manual perf checks

### Incremental Delivery
1. Add US2 (Practice) → test determinism
2. Add US3 (Export) → validate PNG + sidecar
3. Add US4 (Stats)

### Parallel Team Strategy
- One dev on US1 UI while another implements repositories and autosave
- Later, one dev on Practice while another adds Export
