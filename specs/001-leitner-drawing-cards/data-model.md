# Data Model: Leitner Drawing Cards

Date: 2025-11-10  
Branch: 001-leitner-drawing-cards

## Entities

### Deck
- id: string (UUID)
- name: string
- description?: string
- createdAt: ISO datetime
- updatedAt: ISO datetime

### Card
- id: string (UUID)
- deckId: string (FK Deck.id)
- createdAt: ISO datetime
- updatedAt: ISO datetime
- front: CardFace
- back: CardFace
- currentBox: int (1..5)
- lastReviewedAt?: ISO datetime
- dueAt: ISO datetime

### CardFace
- strokes: [Stroke]
- textBlocks: [TextBlock]
- version: int
- thumbHash?: string (quick preview)

### Stroke
- id: string (UUID)
- points: [Point]
- colorRGBA: int (0xAARRGGBB)
- width: double
- alpha: double (0..1)
- tool: enum { pen, eraser }
- startedAt: ISO datetime
- endedAt: ISO datetime

### Point
- x: double
- y: double
- t: int (timestamp ms)
- pressure?: double (0..1)

### TextBlock
- id: string (UUID)
- text: string
- style: TextStyle (font, weight, size, color)
- rect: { x: double, y: double, w: double, h: double }
- align: enum { left, center, right }
- z: int

### LeitnerBox
- level: int (1..5)
- name: string
- reviewInterval: duration (e.g., 0d, 1d, 3d, 7d, 21d)
- priority: int (5 highest priority)

### ScheduleEntry
- cardId: string
- prevBox: int
- nextBox: int
- action: enum { promote, demote, hold }
- ts: ISO datetime
- dueAt: ISO datetime

### ReviewLog
- cardId: string
- ts: ISO datetime
- outcome: enum { correct, incorrect }
- prevBox: int
- nextBox: int
- sessionId: string

## Validation Rules
- Deck name required, ≤ 80 chars
- Card must have at least one of: strokes or textBlocks on any face for export
- Stroke must have ≥ 1 point; width > 0; alpha in [0..1]
- TextBlock rect must be within canvas bounds
- Box transitions limited to 1 step up and reset to 1 on incorrect

## Relationships
- Deck 1..n Card
- Card 1..1 CardFace (front), 1..1 CardFace (back)
- Card 1..n ReviewLog (history)

## Serialization
- JSON is canonical; binary format optional for drawing blobs (length-prefixed byte stream).
- All entities implement toJson/fromJson for portability.
