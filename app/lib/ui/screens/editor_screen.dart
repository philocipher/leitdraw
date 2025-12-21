import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../data/models/card.dart' as models;
import '../../data/repo/deck_repo.dart';
import '../../features/drawing/canvas_widget.dart';

class EditorScreen extends StatefulWidget {
  final String deckId;
  final models.Card card;

  const EditorScreen({
    super.key,
    required this.deckId,
    required this.card,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late models.Card _card;
  bool _showingFront = true;
  Timer? _autosaveTimer;
  bool _isDirty = false;
  Color _currentColor = Colors.black;
  models.ImageAttachment? _scalingImage;
  double _initialScale = 1.0;

  @override
  void initState() {
    super.initState();
    _card = widget.card;
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    if (_isDirty) {
      _save();
    }
    super.dispose();
  }

  void _onFaceChanged(models.CardFace face) {
    setState(() {
      _card = _card.copyWith(
        front: _showingFront ? face : _card.front,
        back: _showingFront ? _card.back : face,
        updatedAt: DateTime.now(),
      );
      _isDirty = true;
    });

    // Autosave after 100ms of inactivity
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 100), () {
      if (_isDirty) {
        _save();
      }
    });
  }

  Future<void> _save() async {
    await CardRepo.save(_card);
    setState(() => _isDirty = false);
  }

  void _flipCard() {
    setState(() => _showingFront = !_showingFront);
  }

  Future<void> _createNewCard() async {
    _autosaveTimer?.cancel();
    if (_isDirty) {
      await _save();
    }

    final newCard = models.Card.create(widget.deckId);
    await CardRepo.save(newCard);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => EditorScreen(
          deckId: widget.deckId,
          card: newCard,
        ),
      ),
    );
  }

  void _addTextBlock() {
    final face = _showingFront ? _card.front : _card.back;
    // Use the current color from canvas
    final newTextBlock = models.TextBlock(
      id: models.TextBlock.generateId(),
      text: 'Tap to edit',
      colorRGBA: _currentColor.value,
      fontSize: 16.0,
      rect: models.TextBlockRect(x: 50, y: 50, w: 200, h: 50),
      align: models.TextAlign.left,
      z: face.textBlocks.length + face.images.length,
    );

    final newFace = face.copyWith(
      textBlocks: [...face.textBlocks, newTextBlock],
    );

    _onFaceChanged(newFace);
  }

  Future<void> _editTextBlock(models.TextBlock block) async {
    final controller = TextEditingController(text: block.text);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Edit Text'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Text',
            hintText: 'Enter text',
          ),
          autofocus: true,
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, {'action': 'delete'}),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => Navigator.pop(
                context, {'action': 'save', 'text': controller.text}),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      final face = _showingFront ? _card.front : _card.back;

      if (result['action'] == 'delete') {
        final updatedBlocks =
            face.textBlocks.where((b) => b.id != block.id).toList();
        _onFaceChanged(face.copyWith(textBlocks: updatedBlocks));
      } else if (result['action'] == 'save') {
        final updatedBlocks = face.textBlocks.map((b) {
          if (b.id == block.id) {
            return models.TextBlock(
              id: b.id,
              text: result['text'] as String,
              colorRGBA: b.colorRGBA,
              fontSize: b.fontSize,
              rect: b.rect,
              align: b.align,
              z: b.z,
            );
          }
          return b;
        }).toList();

        _onFaceChanged(face.copyWith(textBlocks: updatedBlocks));
      }
    }
  }

  void _moveTextBlock(models.TextBlock block, Offset newPosition) {
    final face = _showingFront ? _card.front : _card.back;
    final updatedBlocks = face.textBlocks.map((b) {
      if (b.id == block.id) {
        return models.TextBlock(
          id: b.id,
          text: b.text,
          colorRGBA: b.colorRGBA,
          fontSize: b.fontSize,
          rect: models.TextBlockRect(
            x: newPosition.dx,
            y: newPosition.dy,
            w: b.rect.w,
            h: b.rect.h,
          ),
          align: b.align,
          z: b.z,
        );
      }
      return b;
    }).toList();

    _onFaceChanged(face.copyWith(textBlocks: updatedBlocks));
  }

  Future<void> _addImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    // Copy image to app directory
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/images');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = path.extension(pickedFile.path);
    final newFileName = '${_card.id}_$timestamp$extension';
    final newPath = '${imagesDir.path}/$newFileName';

    await File(pickedFile.path).copy(newPath);

    final face = _showingFront ? _card.front : _card.back;
    final newImage = models.ImageAttachment(
      id: models.ImageAttachment.generateId(),
      path: 'images/$newFileName',
      rect: models.ImageRect(x: 50, y: 50, w: 200, h: 200),
      z: face.textBlocks.length + face.images.length,
    );

    final newFace = face.copyWith(
      images: [...face.images, newImage],
    );

    _onFaceChanged(newFace);
  }

  Future<void> _editImage(models.ImageAttachment image) async {
    final widthController =
        TextEditingController(text: image.rect.w.toStringAsFixed(0));
    final heightController =
        TextEditingController(text: image.rect.h.toStringAsFixed(0));

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Image'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: widthController,
              decoration: const InputDecoration(
                labelText: 'Width',
                suffixText: 'px',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: heightController,
              decoration: const InputDecoration(
                labelText: 'Height',
                suffixText: 'px',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, {'action': 'delete'}),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context, {
              'action': 'save',
              'width': double.tryParse(widthController.text) ?? image.rect.w,
              'height': double.tryParse(heightController.text) ?? image.rect.h,
            }),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      final face = _showingFront ? _card.front : _card.back;

      if (result['action'] == 'delete') {
        final updatedImages =
            face.images.where((img) => img.id != image.id).toList();
        _onFaceChanged(face.copyWith(images: updatedImages));
      } else if (result['action'] == 'save') {
        final updatedImages = face.images.map((img) {
          if (img.id == image.id) {
            return models.ImageAttachment(
              id: img.id,
              path: img.path,
              rect: models.ImageRect(
                x: img.rect.x,
                y: img.rect.y,
                w: result['width'] as double,
                h: result['height'] as double,
              ),
              z: img.z,
            );
          }
          return img;
        }).toList();

        _onFaceChanged(face.copyWith(images: updatedImages));
      }
    }
  }

  void _moveImage(models.ImageAttachment image, Offset newPosition) {
    final face = _showingFront ? _card.front : _card.back;
    final updatedImages = face.images.map((img) {
      if (img.id == image.id) {
        return models.ImageAttachment(
          id: img.id,
          path: img.path,
          rect: models.ImageRect(
            x: newPosition.dx,
            y: newPosition.dy,
            w: img.rect.w,
            h: img.rect.h,
          ),
          z: img.z,
        );
      }
      return img;
    }).toList();

    _onFaceChanged(face.copyWith(images: updatedImages));
  }

  @override
  Widget build(BuildContext context) {
    final currentFace = _showingFront ? _card.front : _card.back;

    return Scaffold(
      appBar: AppBar(
        title: Text(_showingFront ? 'Front' : 'Back'),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined),
            onPressed: _createNewCard,
            tooltip: 'New card',
          ),
          IconButton(
            icon: const Icon(Icons.flip),
            onPressed: _flipCard,
            tooltip: 'Flip card',
          ),
          if (_isDirty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          DrawingCanvas(
            face: currentFace,
            onChanged: _onFaceChanged,
            onAddText: _addTextBlock,
            onAddImage: _addImage,
            onColorChanged: (color) => setState(() => _currentColor = color),
          ),
          // Text blocks overlay
          ...currentFace.textBlocks.map((block) {
            return Positioned(
              left: block.rect.x,
              top: block.rect.y,
              child: Draggable<models.TextBlock>(
                data: block,
                feedback: Container(
                  width: block.rect.w,
                  constraints: BoxConstraints(minHeight: block.rect.h),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Colors.blue.withOpacity(0.7), width: 2),
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    block.text,
                    style: TextStyle(
                      fontSize: block.fontSize,
                      color: Color(block.colorRGBA),
                      decoration: TextDecoration.none,
                      fontFamily: 'Roboto',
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
                childWhenDragging: Container(
                  width: block.rect.w,
                  height: block.rect.h,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                onDragEnd: (details) => _moveTextBlock(block, details.offset),
                child: GestureDetector(
                  onTap: () => _editTextBlock(block),
                  child: Container(
                    width: block.rect.w,
                    constraints: BoxConstraints(minHeight: block.rect.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blue.withOpacity(0.5)),
                      color: Colors.white.withOpacity(0.8),
                    ),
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
                ),
              ),
            );
          }),
          // Image attachments overlay
          ...currentFace.images.map((image) {
            return Positioned(
              left: image.rect.x,
              top: image.rect.y,
              child: Draggable<models.ImageAttachment>(
                data: image,
                feedback: FutureBuilder<File>(
                  future: _getImageFile(image.path),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Container(
                        width: image.rect.w,
                        height: image.rect.h,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: Colors.green.withOpacity(0.7), width: 2),
                        ),
                        child: Image.file(snapshot.data!, fit: BoxFit.cover),
                      );
                    }
                    return Container(
                      width: image.rect.w,
                      height: image.rect.h,
                      color: Colors.grey[300],
                    );
                  },
                ),
                childWhenDragging: Container(
                  width: image.rect.w,
                  height: image.rect.h,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                onDragEnd: (details) => _moveImage(image, details.offset),
                child: GestureDetector(
                  onTap: () => _editImage(image),
                  onScaleStart: (details) {
                    // Store initial scale
                    setState(() {
                      _scalingImage = image;
                      _initialScale = 1.0;
                    });
                  },
                  onScaleUpdate: (details) {
                    if (_scalingImage?.id == image.id && details.scale != 1.0) {
                      final newWidth =
                          image.rect.w * details.scale / _initialScale;
                      final newHeight =
                          image.rect.h * details.scale / _initialScale;

                      // Update the image size in real-time
                      final face = _showingFront ? _card.front : _card.back;
                      final updatedImages = face.images.map((img) {
                        if (img.id == image.id) {
                          return models.ImageAttachment(
                            id: img.id,
                            path: img.path,
                            rect: models.ImageRect(
                              x: img.rect.x,
                              y: img.rect.y,
                              w: newWidth,
                              h: newHeight,
                            ),
                            z: img.z,
                          );
                        }
                        return img;
                      }).toList();

                      _onFaceChanged(face.copyWith(images: updatedImages));
                      _initialScale = details.scale;
                    }
                  },
                  onScaleEnd: (details) {
                    setState(() {
                      _scalingImage = null;
                      _initialScale = 1.0;
                    });
                  },
                  child: FutureBuilder<File>(
                    future: _getImageFile(image.path),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Container(
                          width: image.rect.w,
                          height: image.rect.h,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.green.withOpacity(0.5)),
                          ),
                          child: Image.file(snapshot.data!, fit: BoxFit.cover),
                        );
                      }
                      return Container(
                        width: image.rect.w,
                        height: image.rect.h,
                        color: Colors.grey[300],
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<File> _getImageFile(String relativePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    return File('${appDir.path}/$relativePath');
  }
}
