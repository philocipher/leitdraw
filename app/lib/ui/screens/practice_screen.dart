import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/models/card.dart' as models;
import '../../data/repo/deck_repo.dart';
import '../../features/leitner/scheduler.dart';

class PracticeScreen extends StatefulWidget {
  final String? deckId;

  const PracticeScreen({super.key, this.deckId});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  List<models.Card> _dueCards = [];
  int _currentIndex = 0;
  bool _showingFront = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDueCards();
  }

  Future<void> _loadDueCards() async {
    setState(() => _loading = true);
    final cards = widget.deckId != null
        ? await CardRepo.getDueCards(widget.deckId!)
        : await CardRepo.getAllDueCards();
    setState(() {
      _dueCards = cards;
      _loading = false;
    });

    if (_dueCards.isEmpty && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All cards reviewed!')),
      );
    }
  }

  Future<void> _reviewCard(bool correct) async {
    if (_currentIndex >= _dueCards.length) return;

    final card = _dueCards[_currentIndex];
    final updatedCard = correct
        ? LeitnerScheduler.promote(card)
        : LeitnerScheduler.demote(card);

    await CardRepo.save(updatedCard);

    setState(() {
      _currentIndex++;
      _showingFront = true;
    });

    if (_currentIndex >= _dueCards.length) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Practice session complete!')),
        );
      }
    }
  }

  void _flipCard() {
    setState(() => _showingFront = !_showingFront);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentIndex >= _dueCards.length) {
      return const Scaffold(
        body: Center(child: Text('No more cards')),
      );
    }

    final card = _dueCards[_currentIndex];
    final currentFace = _showingFront ? card.front : card.back;

    return Scaffold(
      appBar: AppBar(
        title: Text('Practice (${_currentIndex + 1}/${_dueCards.length})'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Box ${card.currentBox}'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Card display
          Expanded(
            child: GestureDetector(
              onTap: _flipCard,
              child: Container(
                color: Colors.white,
                child: Stack(
                  children: [
                    // Draw strokes
                    CustomPaint(
                      painter: _StrokePainter(strokes: currentFace.strokes),
                      size: Size.infinite,
                    ),
                    // Draw text blocks
                    ...currentFace.textBlocks.map((block) {
                      return Positioned(
                        left: block.rect.x,
                        top: block.rect.y,
                        child: Container(
                          width: block.rect.w,
                          constraints: BoxConstraints(minHeight: block.rect.h),
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            block.text,
                            style: TextStyle(
                              fontSize: block.fontSize,
                              color: Color(block.colorRGBA),
                            ),
                            textAlign: block.align == models.TextAlign.center
                                ? TextAlign.center
                                : block.align == models.TextAlign.right
                                    ? TextAlign.right
                                    : TextAlign.left,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ),
                      );
                    }),
                    // Draw images
                    ...currentFace.images.map((image) {
                      return Positioned(
                        left: image.rect.x,
                        top: image.rect.y,
                        width: image.rect.w,
                        height: image.rect.h,
                        child: FutureBuilder<File>(
                          future: _getImageFile(image.path),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return Image.file(snapshot.data!,
                                  fit: BoxFit.cover);
                            }
                            return Container(color: Colors.grey[300]);
                          },
                        ),
                      );
                    }),
                    // Flip hint
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _showingFront ? 'Tap to flip' : 'Back side',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Review buttons
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _reviewCard(false),
                      icon: const Icon(Icons.close),
                      label: const Text('Incorrect'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _reviewCard(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Correct'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<File> _getImageFile(String relativePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    return File('${appDir.path}/$relativePath');
  }
}

class _StrokePainter extends CustomPainter {
  final List<models.Stroke> strokes;

  _StrokePainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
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
  bool shouldRepaint(_StrokePainter oldDelegate) {
    return true;
  }
}
