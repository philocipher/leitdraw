class Point {
  final double x;
  final double y;
  final int t;
  final double? pressure;

  Point({
    required this.x,
    required this.y,
    required this.t,
    this.pressure,
  });

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        't': t,
        if (pressure != null) 'pressure': pressure,
      };

  factory Point.fromJson(Map<String, dynamic> json) => Point(
        x: json['x'].toDouble(),
        y: json['y'].toDouble(),
        t: json['t'],
        pressure: json['pressure']?.toDouble(),
      );
}

enum DrawTool { pen, eraser }

class Stroke {
  final String id;
  final List<Point> points;
  final int colorRGBA;
  final double width;
  final double alpha;
  final DrawTool tool;
  final DateTime startedAt;
  final DateTime endedAt;

  Stroke({
    required this.id,
    required this.points,
    required this.colorRGBA,
    required this.width,
    required this.alpha,
    required this.tool,
    required this.startedAt,
    required this.endedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'points': points.map((p) => p.toJson()).toList(),
        'colorRGBA': colorRGBA,
        'width': width,
        'alpha': alpha,
        'tool': tool.name,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
      };

  factory Stroke.fromJson(Map<String, dynamic> json) => Stroke(
        id: json['id'],
        points: (json['points'] as List).map((p) => Point.fromJson(p)).toList(),
        colorRGBA: json['colorRGBA'],
        width: json['width'].toDouble(),
        alpha: json['alpha'].toDouble(),
        tool: DrawTool.values.byName(json['tool']),
        startedAt: DateTime.parse(json['startedAt']),
        endedAt: DateTime.parse(json['endedAt']),
      );

  static String generateId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'stroke_$timestamp';
  }
}

enum TextAlign { left, center, right }

class TextBlockRect {
  final double x;
  final double y;
  final double w;
  final double h;

  TextBlockRect(
      {required this.x, required this.y, required this.w, required this.h});

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 'w': w, 'h': h};

  factory TextBlockRect.fromJson(Map<String, dynamic> json) => TextBlockRect(
        x: json['x'].toDouble(),
        y: json['y'].toDouble(),
        w: json['w'].toDouble(),
        h: json['h'].toDouble(),
      );
}

class TextBlock {
  final String id;
  final String text;
  final int colorRGBA;
  final double fontSize;
  final TextBlockRect rect;
  final TextAlign align;
  final int z;

  TextBlock({
    required this.id,
    required this.text,
    required this.colorRGBA,
    required this.fontSize,
    required this.rect,
    required this.align,
    required this.z,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'colorRGBA': colorRGBA,
        'fontSize': fontSize,
        'rect': rect.toJson(),
        'align': align.name,
        'z': z,
      };

  factory TextBlock.fromJson(Map<String, dynamic> json) => TextBlock(
        id: json['id'],
        text: json['text'],
        colorRGBA: json['colorRGBA'],
        fontSize: json['fontSize'].toDouble(),
        rect: TextBlockRect.fromJson(json['rect']),
        align: TextAlign.values.byName(json['align']),
        z: json['z'],
      );

  static String generateId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'text_$timestamp';
  }
}

class ImageRect {
  final double x;
  final double y;
  final double w;
  final double h;

  ImageRect(
      {required this.x, required this.y, required this.w, required this.h});

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 'w': w, 'h': h};

  factory ImageRect.fromJson(Map<String, dynamic> json) => ImageRect(
        x: json['x'].toDouble(),
        y: json['y'].toDouble(),
        w: json['w'].toDouble(),
        h: json['h'].toDouble(),
      );
}

class ImageAttachment {
  final String id;
  final String path; // Relative path to image file
  final ImageRect rect;
  final int z;

  ImageAttachment({
    required this.id,
    required this.path,
    required this.rect,
    required this.z,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'rect': rect.toJson(),
        'z': z,
      };

  factory ImageAttachment.fromJson(Map<String, dynamic> json) =>
      ImageAttachment(
        id: json['id'],
        path: json['path'],
        rect: ImageRect.fromJson(json['rect']),
        z: json['z'],
      );

  static String generateId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'image_$timestamp';
  }
}

class CardFace {
  final List<Stroke> strokes;
  final List<TextBlock> textBlocks;
  final List<ImageAttachment> images;
  final int version;

  CardFace({
    required this.strokes,
    required this.textBlocks,
    this.images = const [],
    this.version = 1,
  });

  factory CardFace.empty() =>
      CardFace(strokes: [], textBlocks: [], images: [], version: 1);

  Map<String, dynamic> toJson() => {
        'strokes': strokes.map((s) => s.toJson()).toList(),
        'textBlocks': textBlocks.map((t) => t.toJson()).toList(),
        'images': images.map((i) => i.toJson()).toList(),
        'version': version,
      };

  factory CardFace.fromJson(Map<String, dynamic> json) => CardFace(
        strokes:
            (json['strokes'] as List).map((s) => Stroke.fromJson(s)).toList(),
        textBlocks: (json['textBlocks'] as List)
            .map((t) => TextBlock.fromJson(t))
            .toList(),
        images: (json['images'] as List?)
                ?.map((i) => ImageAttachment.fromJson(i))
                .toList() ??
            [],
        version: json['version'] ?? 1,
      );

  CardFace copyWith({
    List<Stroke>? strokes,
    List<TextBlock>? textBlocks,
    List<ImageAttachment>? images,
    int? version,
  }) =>
      CardFace(
        strokes: strokes ?? this.strokes,
        textBlocks: textBlocks ?? this.textBlocks,
        images: images ?? this.images,
        version: version ?? this.version,
      );
}

class Card {
  final String id;
  final String deckId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CardFace front;
  final CardFace back;
  final int currentBox;
  final DateTime? lastReviewedAt;
  final DateTime dueAt;

  Card({
    required this.id,
    required this.deckId,
    required this.createdAt,
    required this.updatedAt,
    required this.front,
    required this.back,
    this.currentBox = 1,
    this.lastReviewedAt,
    required this.dueAt,
  });

  factory Card.create(String deckId) {
    final now = DateTime.now();
    return Card(
      id: _generateId(),
      deckId: deckId,
      createdAt: now,
      updatedAt: now,
      front: CardFace.empty(),
      back: CardFace.empty(),
      currentBox: 1,
      dueAt: now,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'deckId': deckId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'front': front.toJson(),
        'back': back.toJson(),
        'currentBox': currentBox,
        'lastReviewedAt': lastReviewedAt?.toIso8601String(),
        'dueAt': dueAt.toIso8601String(),
      };

  factory Card.fromJson(Map<String, dynamic> json) => Card(
        id: json['id'],
        deckId: json['deckId'],
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
        front: CardFace.fromJson(json['front']),
        back: CardFace.fromJson(json['back']),
        currentBox: json['currentBox'],
        lastReviewedAt: json['lastReviewedAt'] != null
            ? DateTime.parse(json['lastReviewedAt'])
            : null,
        dueAt: DateTime.parse(json['dueAt']),
      );

  Card copyWith({
    CardFace? front,
    CardFace? back,
    int? currentBox,
    DateTime? lastReviewedAt,
    DateTime? dueAt,
    DateTime? updatedAt,
  }) =>
      Card(
        id: id,
        deckId: deckId,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
        front: front ?? this.front,
        back: back ?? this.back,
        currentBox: currentBox ?? this.currentBox,
        lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
        dueAt: dueAt ?? this.dueAt,
      );

  static String _generateId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 10000).toString().padLeft(4, '0');
    return 'card_${timestamp}_$random';
  }
}
