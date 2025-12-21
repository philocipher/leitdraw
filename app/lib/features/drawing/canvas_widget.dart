import 'package:flutter/material.dart';
import '../../data/models/card.dart' as models;

class DrawingCanvas extends StatefulWidget {
  final models.CardFace face;
  final ValueChanged<models.CardFace> onChanged;
  final VoidCallback? onAddText;
  final VoidCallback? onAddImage;
  final ValueChanged<Color>? onColorChanged;

  const DrawingCanvas({
    super.key,
    required this.face,
    required this.onChanged,
    this.onAddText,
    this.onAddImage,
    this.onColorChanged,
  });

  @override
  State<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<DrawingCanvas> {
  models.DrawTool _currentTool = models.DrawTool.pen;
  Color _currentColor = Colors.black;
  double _penWidth = 3.0;
  double _eraserWidth = 10.0;
  final List<List<models.Stroke>> _undoStack = [];
  final List<List<models.Stroke>> _redoStack = [];
  models.Stroke? _currentStroke;

  // Common drawing colors
  final List<Color> _colorPalette = [
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.brown,
    Colors.grey,
  ];

  @override
  void initState() {
    super.initState();
    _undoStack.add(List.from(widget.face.strokes));
  }

  void _onPanStart(DragStartDetails details) {
    _redoStack.clear();
    final now = DateTime.now();
    setState(() {
      _currentStroke = models.Stroke(
        id: models.Stroke.generateId(),
        tool: _currentTool,
        points: [
          models.Point(
            x: details.localPosition.dx,
            y: details.localPosition.dy,
            t: now.millisecondsSinceEpoch,
          )
        ],
        colorRGBA: _currentColor.value,
        width: _currentTool == models.DrawTool.pen ? _penWidth : _eraserWidth,
        alpha: 1.0,
        startedAt: now,
        endedAt: now,
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_currentStroke == null) return;

    setState(() {
      final now = DateTime.now();
      _currentStroke = models.Stroke(
        id: _currentStroke!.id,
        tool: _currentStroke!.tool,
        points: [
          ..._currentStroke!.points,
          models.Point(
            x: details.localPosition.dx,
            y: details.localPosition.dy,
            t: now.millisecondsSinceEpoch,
          ),
        ],
        colorRGBA: _currentStroke!.colorRGBA,
        width: _currentStroke!.width,
        alpha: _currentStroke!.alpha,
        startedAt: _currentStroke!.startedAt,
        endedAt: now,
      );
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_currentStroke == null) return;

    final newStrokes = [...widget.face.strokes, _currentStroke!];
    _undoStack.add(List.from(newStrokes));

    // Keep undo stack at max 50 items
    if (_undoStack.length > 50) {
      _undoStack.removeAt(0);
    }

    widget.onChanged(widget.face.copyWith(strokes: newStrokes));
    setState(() => _currentStroke = null);
  }

  void _undo() {
    if (_undoStack.length <= 1) return;

    setState(() {
      _redoStack.add(_undoStack.removeLast());
      final previous = _undoStack.last;
      widget.onChanged(widget.face.copyWith(strokes: previous));
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;

    setState(() {
      final next = _redoStack.removeLast();
      _undoStack.add(next);
      widget.onChanged(widget.face.copyWith(strokes: next));
    });
  }

  void _clear() {
    _redoStack.clear();
    _undoStack.add([]);
    widget.onChanged(widget.face.copyWith(
      strokes: [],
      textBlocks: [],
      images: [],
    ));
    setState(() {});
  }

  String _getColorName(Color color) {
    if (color == Colors.black) return 'Black';
    if (color == Colors.red) return 'Red';
    if (color == Colors.blue) return 'Blue';
    if (color == Colors.green) return 'Green';
    if (color == Colors.orange) return 'Orange';
    if (color == Colors.purple) return 'Purple';
    if (color == Colors.brown) return 'Brown';
    if (color == Colors.grey) return 'Grey';
    return 'Color';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: Colors.grey[200],
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Pen tool
                IconButton(
                  icon: const Icon(Icons.edit),
                  color:
                      _currentTool == models.DrawTool.pen ? Colors.blue : null,
                  onPressed: () =>
                      setState(() => _currentTool = models.DrawTool.pen),
                  tooltip: 'Pen',
                ),
                if (_currentTool == models.DrawTool.pen) ...[
                  const SizedBox(width: 4),
                  PopupMenuButton<double>(
                    tooltip: 'Pen size',
                    onSelected: (value) => setState(() => _penWidth = value),
                    itemBuilder: (context) => [
                      const PopupMenuItem<double>(
                          value: 1.0, child: Text('Hairline (1)')),
                      const PopupMenuItem<double>(
                          value: 3.0, child: Text('Fine (3)')),
                      const PopupMenuItem<double>(
                          value: 6.0, child: Text('Medium (6)')),
                      const PopupMenuItem<double>(
                          value: 10.0, child: Text('Bold (10)')),
                    ],
                    child: Row(
                      children: [
                        const Icon(Icons.brush),
                        const SizedBox(width: 4),
                        Text('${_penWidth.toStringAsFixed(0)}'),
                      ],
                    ),
                  ),
                ],
                // Eraser tool
                IconButton(
                  icon: const Icon(Icons.backspace_outlined),
                  color: _currentTool == models.DrawTool.eraser
                      ? Colors.red
                      : null,
                  onPressed: () =>
                      setState(() => _currentTool = models.DrawTool.eraser),
                  tooltip: 'Eraser',
                ),
                if (_currentTool == models.DrawTool.eraser) ...[
                  const SizedBox(width: 4),
                  PopupMenuButton<double>(
                    tooltip: 'Eraser size',
                    onSelected: (value) => setState(() => _eraserWidth = value),
                    itemBuilder: (context) => [
                      const PopupMenuItem<double>(
                          value: 6.0, child: Text('Small (6)')),
                      const PopupMenuItem<double>(
                          value: 10.0, child: Text('Medium (10)')),
                      const PopupMenuItem<double>(
                          value: 16.0, child: Text('Large (16)')),
                      const PopupMenuItem<double>(
                          value: 24.0, child: Text('XL (24)')),
                      const PopupMenuItem<double>(
                          value: 32.0, child: Text('XXL (32)')),
                      const PopupMenuItem<double>(
                          value: 48.0, child: Text('XXXL (48)')),
                    ],
                    child: Row(
                      children: [
                        const Icon(Icons.brush),
                        const SizedBox(width: 4),
                        Text('${_eraserWidth.toStringAsFixed(0)}'),
                      ],
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                // Text tool
                if (widget.onAddText != null)
                  IconButton(
                    icon: const Icon(Icons.text_fields),
                    onPressed: widget.onAddText,
                    tooltip: 'Add text',
                  ),
                // Image tool
                if (widget.onAddImage != null)
                  IconButton(
                    icon: const Icon(Icons.image),
                    onPressed: widget.onAddImage,
                    tooltip: 'Add image',
                  ),
                const SizedBox(width: 8),
                // Color picker
                PopupMenuButton<Color>(
                  icon: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _currentColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey, width: 2),
                    ),
                  ),
                  tooltip: 'Color',
                  onSelected: (color) {
                    setState(() => _currentColor = color);
                    widget.onColorChanged?.call(color);
                  },
                  itemBuilder: (context) => _colorPalette.map((color) {
                    return PopupMenuItem<Color>(
                      value: color,
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(_getColorName(color)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.undo),
                  onPressed: _undoStack.length > 1 ? _undo : null,
                  tooltip: 'Undo',
                ),
                IconButton(
                  icon: const Icon(Icons.redo),
                  onPressed: _redoStack.isNotEmpty ? _redo : null,
                  tooltip: 'Redo',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: (widget.face.strokes.isNotEmpty ||
                          widget.face.textBlocks.isNotEmpty ||
                          widget.face.images.isNotEmpty)
                      ? _clear
                      : null,
                  tooltip: 'Clear all',
                ),
              ],
            ),
          ),
        ),
        // Canvas
        Expanded(
          child: Container(
            color: Colors.white,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: ClipRect(
                child: CustomPaint(
                  painter: _CanvasPainter(
                    strokes: widget.face.strokes,
                    currentStroke: _currentStroke,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CanvasPainter extends CustomPainter {
  final List<models.Stroke> strokes;
  final models.Stroke? currentStroke;

  _CanvasPainter({
    required this.strokes,
    this.currentStroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw all strokes
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }

    // Draw current stroke
    if (currentStroke != null) {
      _drawStroke(canvas, currentStroke!);
    }
  }

  void _drawStroke(Canvas canvas, models.Stroke stroke) {
    if (stroke.points.isEmpty) return;

    final paint = Paint()
      ..strokeWidth = stroke.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (stroke.tool == models.DrawTool.pen) {
      paint.color = Color(stroke.colorRGBA);
    } else {
      paint.color = Colors.white;
    }

    final path = Path();
    path.moveTo(stroke.points[0].x, stroke.points[0].y);

    for (int i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].x, stroke.points[i].y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CanvasPainter oldDelegate) {
    return true;
  }
}
