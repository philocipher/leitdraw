import 'package:flutter/material.dart';
import '../../data/models/deck.dart';
import '../../data/repo/deck_repo.dart';
import 'deck_detail_screen.dart';
import 'practice_screen.dart';
import 'leitner_boxes_screen.dart';

class DecksScreen extends StatefulWidget {
  const DecksScreen({super.key});

  @override
  State<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends State<DecksScreen> {
  List<Deck> _decks = [];
  int _totalDueCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDecks();
  }

  Future<void> _loadDecks() async {
    setState(() => _loading = true);
    final decks = await DeckRepo.getAll();
    final allDueCards = await CardRepo.getAllDueCards();
    setState(() {
      _decks = decks;
      _totalDueCount = allDueCards.length;
      _loading = false;
    });
  }

  Future<void> _createDeck() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Deck'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Deck Name',
            hintText: 'Enter deck name',
          ),
          autofocus: true,
          maxLength: 80,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (result == true && controller.text.trim().isNotEmpty) {
      final deck = Deck.create(controller.text.trim());
      await DeckRepo.save(deck);
      await _loadDecks();

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DeckDetailScreen(deck: deck),
          ),
        ).then((_) => _loadDecks());
      }
    }
  }

  Future<void> _deleteDeck(Deck deck) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Deck'),
        content: Text('Delete "${deck.name}" and all its cards?'),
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
      await DeckRepo.delete(deck.id);
      await _loadDecks();
    }
  }

  void _startPracticeAll() {
    if (_totalDueCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No cards due for review')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PracticeScreen(),
      ),
    ).then((_) => _loadDecks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LeitDraw'),
        actions: [
          IconButton(
            icon: const Icon(Icons.view_module_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LeitnerBoxesScreen(),
                ),
              ).then((_) => _loadDecks());
            },
            tooltip: 'Leitner Boxes',
          ),
          if (_totalDueCount > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Badge(
                  label: Text('$_totalDueCount'),
                  child: IconButton(
                    icon: const Icon(Icons.school),
                    onPressed: _startPracticeAll,
                    tooltip: 'Practice all due cards',
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'LeitDraw',
                applicationVersion: '0.1.0',
                applicationLegalese:
                    'این برنامه مخصوص فیزیکدان جوان، آقای محمدحسین شعبانی مقدم طراحی شده است.',
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _decks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.style, size: 100, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No decks yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to create your first deck',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDecks,
                  child: ListView.builder(
                    itemCount: _decks.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final deck = _decks[index];
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.style),
                          ),
                          title: Text(deck.name),
                          subtitle: deck.description != null
                              ? Text(deck.description!)
                              : null,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteDeck(deck),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DeckDetailScreen(deck: deck),
                              ),
                            ).then((_) => _loadDecks());
                          },
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createDeck,
        child: const Icon(Icons.add),
      ),
    );
  }
}
