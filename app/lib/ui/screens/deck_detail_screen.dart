import 'package:flutter/material.dart';
import '../../data/models/deck.dart';
import '../../data/models/card.dart' as models;
import '../../data/repo/deck_repo.dart';
import 'editor_screen.dart';
import 'practice_screen.dart';

class DeckDetailScreen extends StatefulWidget {
  final Deck deck;

  const DeckDetailScreen({super.key, required this.deck});

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  List<models.Card> _cards = [];
  int _dueCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    setState(() => _loading = true);
    final cards = await CardRepo.getByDeck(widget.deck.id);
    final dueCards = await CardRepo.getDueCards(widget.deck.id);
    setState(() {
      _cards = cards;
      _dueCount = dueCards.length;
      _loading = false;
    });
  }

  Future<void> _createCard() async {
    final card = models.Card.create(widget.deck.id);
    await CardRepo.save(card);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditorScreen(
            deckId: widget.deck.id,
            card: card,
          ),
        ),
      ).then((_) => _loadCards());
    }
  }

  Future<void> _deleteCard(models.Card card) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Card'),
        content: const Text('Delete this card permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await CardRepo.delete(card.id);
      await _loadCards();
    }
  }

  void _startPractice() {
    if (_dueCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No cards due for review')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PracticeScreen(deckId: widget.deck.id),
      ),
    ).then((_) => _loadCards());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.name),
        actions: [
          if (_dueCount > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Badge(
                  label: Text('$_dueCount'),
                  child: IconButton(
                    icon: const Icon(Icons.school),
                    onPressed: _startPractice,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cards.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.layers, size: 100, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No cards yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to create your first card',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCards,
                  child: ListView.builder(
                    itemCount: _cards.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final card = _cards[index];
                      final isDue = card.dueAt.isBefore(DateTime.now());

                      return Card(
                        color: isDue ? Colors.blue[50] : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isDue ? Colors.blue : Colors.grey,
                            child: Text('${card.currentBox}'),
                          ),
                          title: Text('Card ${index + 1}'),
                          subtitle: Text(
                            isDue
                                ? 'Due now (Box ${card.currentBox})'
                                : 'Due ${_formatDate(card.dueAt)} (Box ${card.currentBox})',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteCard(card),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditorScreen(
                                  deckId: widget.deck.id,
                                  card: card,
                                ),
                              ),
                            ).then((_) => _loadCards());
                          },
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createCard,
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);

    if (diff.inDays == 0) {
      return 'today';
    } else if (diff.inDays == 1) {
      return 'tomorrow';
    } else if (diff.inDays < 7) {
      return 'in ${diff.inDays} days';
    } else {
      return 'in ${diff.inDays ~/ 7} weeks';
    }
  }
}
