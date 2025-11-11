# Internal Contracts: Leitner Drawing Cards

Date: 2025-11-10

## CreateDeck(name: String) → Deck
- Errors: name empty, duplicate name

## AddCard(deckId: String) → Card
- Errors: deck not found

## EditCardFace(cardId: String, side: enum { front, back }, ops: [DrawOp|TextOp]) → CardFace
- DrawOp: addStroke(stroke), eraseStroke(id), undo(), redo()
- TextOp: addText(block), updateText(id,text), moveText(id,rect), deleteText(id)
- Errors: card not found, invalid op

## PracticeNextDue(deckId: String) → Card | null
- Returns earliest-due highest-priority card or null if none due.
- Errors: deck not found

## SubmitReview(cardId: String, outcome: enum { correct, incorrect }) → ReviewResult
- ReviewResult: { cardId, prevBox, nextBox, dueAt }
- Errors: card not found

## ExportCard(cardId: String) → [PNGFrontPath, PNGBackPath, JSONSidecarPath]
- Errors: card not found, file write error

## ExportDeck(deckId: String) → ExportReport
- ExportReport: { deckId, count, paths: [ { cardId, frontPng, backPng, sidecar } ] }
- Errors: deck not found, partial write error

## Data Integrity
- All write operations perform temp write then atomic rename.

## Error Handling Strategy
- Return Result<T, ErrorCode> objects internally; UI maps to messages.
