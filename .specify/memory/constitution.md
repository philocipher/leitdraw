<!--
Sync Impact Report
Version change: (placeholder) -> 1.0.0 (initial ratification)
Modified principles: Initialized all (new)
Added sections: Quality & Performance Standards; Development Workflow & Quality Gates
Removed sections: None
Templates requiring updates:
  .specify/templates/plan-template.md ✅ updated (Constitution Check gates aligned)
	.specify/templates/spec-template.md ✅ updated (functional requirements aligned with constitution)
  .specify/templates/tasks-template.md ✅ updated (Android structure + principle-driven tasks)
	.specify/templates/commands/*.md ⚠ pending (no command templates found to review)
Deferred TODOs: None
Rationale: Establish first concrete constitution for LeitDraw Android app focusing on fast creative Leitner flashcards with drawing + text, offline-first performance, deterministic scheduling, test discipline, and data privacy.
-->

# LeitDraw Constitution

## Core Principles

### I. Performance & Responsiveness (NON-NEGOTIABLE)
LeitDraw MUST deliver a fluid, 60fps experience on mid-range Android devices (3 years old),
with <150ms cold start to first interactive screen (excluding OS splash) and <50ms card
flip/render latency. All drawing interactions MUST remain responsive under typical card
complexity (≤ 500 strokes per side). Operations MUST be optimized for battery efficiency:
no background polling loops; scheduling calculations MUST run only on demand.
Rationale: The app’s primary value is fast creative spaced repetition; lag destroys flow
and learning effectiveness.

### II. Frictionless Creative Flashcards
Users MUST be able to create, edit, and review cards that include freehand drawings and
rich text on BOTH sides. The UI MUST minimize taps: create → draw → type → save in ≤ 3
gestures. All card content MUST autosave locally without blocking the UI. Undo/redo stacks
per side MUST retain at least 50 operations. Gesture latency MUST remain imperceptible.
Rationale: Seamless creativity increases retention and differentiates LeitDraw from plain
text flashcard apps.

### III. Deterministic Leitner Scheduling Integrity
Spaced repetition scheduling MUST follow a transparent, deterministic Leitner box model.
Algorithm MUST: (a) promote on correct recall, (b) demote on failure, (c) surface due cards
strictly by due timestamp and box priority. Scheduling data MUST be persisted atomically.
Any algorithm change MUST include migration logic and test coverage proving unchanged
behavior for legacy data (unless explicitly versioned). Rationale: Trust in scheduling is
critical; unpredictability undermines learning outcomes.

### IV. Test-Driven Stability & Efficiency
All core logic (drawing data structures, stroke rendering pipeline, scheduling algorithm,
storage, serialization) MUST have unit tests created before implementation (red → green →
refactor). Instrumentation tests MUST cover at least: app startup, card creation/edit,
review flow (correct/incorrect), data persistence, and undo/redo. Performance tests SHOULD
assert startup time, frame rendering under load, and battery-friendly behavior (no waking
alarms or runaway CPU). Failed tests MUST block release. Rationale: Test-first prevents
regressions in performance and learning integrity.

### V. Data Privacy & Local Control
All user content (cards, drawings, scheduling metadata) MUST remain local unless the user
explicitly opts into sync/export features (future). Data MUST be stored using encrypted
storage APIs when available (e.g., Android Keystore for sensitive keys). No third-party
network calls for analytics or ads are permitted in core app. Logging MUST exclude
personal content (only structural events). Rationale: Users create sensitive study and
personal sketches; privacy builds trust.

## Quality & Performance Standards
Mandatory constraints guiding implementation:
- Rendering: Maintain 60fps drawing and transitions on target baseline device.
- Memory: Single card view (both sides cached) SHOULD remain under 50MB resident memory.
- Persistence: Save operations MUST complete <100ms (batched if needed) without blocking UI.
- Offline: All primary functionality (create, edit, review) MUST work fully offline.
- Error Handling: Any storage or serialization failure MUST surface a non-blocking retry path.
- Accessibility: Text entry and card navigation MUST be accessible (TalkBack labels, contrast).

**Version**: 1.0.0 | **Ratified**: 2025-11-10 | **Last Amended**: 2025-11-10
