import 'package:flutter/material.dart';
import '../../data/models/card.dart' as models;
import '../../data/repo/deck_repo.dart';
import 'editor_screen.dart';

class BoxCardsScreen extends StatefulWidget {
  final int boxNumber;

  const BoxCardsScreen({super.key, required this.boxNumber});

  @override
  State<BoxCardsScreen> createState() => _BoxCardsScreenState();
}

class _BoxCardsScreenState extends State<BoxCardsScreen> {
  List<models.Card> _cards = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    setState(() => _loading = true);
    final cards = await CardRepo.getAllCardsByBox(widget.boxNumber);
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  String _getBoxDescription(int box) {
    switch (box) {
      case 1:
        return 'New cards - Due immediately';
      case 2:
        return 'Learning - Due after 1 day';
      case 3:
        return 'Reviewing - Due after 3 days';
      case 4:
        return 'Familiar - Due after 7 days';
      case 5:
        return 'Mastered - Due after 21 days';
      default:
        return '';
    }
  }

  Color _getBoxColor(int box) {
    switch (box) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);

    if (difference.isNegative) {
      return 'Due now';
    } else if (difference.inDays == 0) {
      return 'Due today';
    } else if (difference.inDays == 1) {
      return 'Due tomorrow';
    } else {
      return 'Due in ${difference.inDays} days';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Box ${widget.boxNumber}'),
        backgroundColor: _getBoxColor(widget.boxNumber).withOpacity(0.2),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: _getBoxColor(widget.boxNumber).withOpacity(0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getBoxColor(widget.boxNumber),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${widget.boxNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getBoxDescription(widget.boxNumber),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${_cards.length} ${_cards.length == 1 ? 'card' : 'cards'}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _cards.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined,
                                size: 100, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No cards in this box',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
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
                                  backgroundColor:
                                      _getBoxColor(widget.boxNumber),
                                  child: Text(
                                    '${widget.boxNumber}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text('Card ${index + 1}'),
                                subtitle: Text(_formatDate(card.dueAt)),
                                trailing: const Icon(Icons.arrow_forward_ios,
                                    size: 16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditorScreen(
                                        deckId: card.deckId,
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
          ),
        ],
      ),
    );
  }
}
