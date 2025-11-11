# Research: Leitner Drawing Cards

Date: 2025-11-10
Branch: 001-leitner-drawing-cards

## Decisions and Rationale

### Models: codegen vs manual
- Decision: Manual model classes with explicit toJson/fromJson for MVP.
- Rationale: Fewer dependencies and build steps; faster iteration tonight.
- Alternatives: freezed + json_serializable (pros: immutability, boilerplate reduction; cons: setup/build time).

### PNG fidelity tests: golden vs perceptual hash
- Decision: Perceptual hash on known fixtures for PNG export correctness.
- Rationale: Stable across environments; simpler to set up for one-night build.
- Alternatives: Golden tests (pros: exact pixel diffs; cons: brittle with rendering and fonts across platforms).

### Storage and autosave strategy
- Decision: Files-only storage: JSON for entities; binary blobs for heavy drawing if needed. Autosave via debounced temp-write + atomic rename.
- Rationale: Avoid DB migrations; easy to inspect; atomic guarantees with rename.
- Alternatives: SQLite/Isar (pros: queries and relationships; cons: setup and migration overhead not needed for MVP).

### Drawing pipeline
- Decision: Vector strokes with points (x,y,t,pressure?), RGBA color, width, tool enum. Render via CustomPainter; RepaintBoundary for PNG export.
- Alternatives: Raster layers per operation (cons: merging complexity); Skia picture recording (pros: speed; cons: more complex).

### Scheduling algorithm
- Decision: Classic Leitner with 5 boxes: new->1; correct: +1 box (cap at 5); incorrect: demote to 1; due intervals: {0d, 1d, 3d, 7d, 21d}; deterministic ordering by (dueAt asc, box desc priority, createdAt asc, id asc).
- Alternatives: SM-2/E-Factor algorithms (cons: more parameters, complexity for MVP).

## Best Practices Notes
- Use RepaintBoundary to capture widget as image for export.
- Keep canvas isolated/stateful to avoid unnecessary parent rebuilds.
- Use Isolate for PNG encoding if needed to avoid jank (optional optimization for later).
- Always write to temp files and rename to final path to ensure atomicity.

## Unresolved (Future)
- Optional binary serialization format details (beyond JSON baseline) can be introduced post-MVP.
