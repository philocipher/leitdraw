import 'package:flutter/material.dart';
import '../../data/repo/deck_repo.dart';
import 'box_cards_screen.dart';

class LeitnerBoxesScreen extends StatefulWidget {
  const LeitnerBoxesScreen({super.key});

  @override
  State<LeitnerBoxesScreen> createState() => _LeitnerBoxesScreenState();
}

class _LeitnerBoxesScreenState extends State<LeitnerBoxesScreen> {
  Map<int, int> _boxCounts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBoxCounts();
  }

  Future<void> _loadBoxCounts() async {
    setState(() => _loading = true);
    final counts = await CardRepo.getCardCountsByBox();
    setState(() {
      _boxCounts = counts;
      _loading = false;
    });
  }

  String _getBoxTitle(int box) {
    switch (box) {
      case 1:
        return 'New';
      case 2:
        return 'Learning';
      case 3:
        return 'Reviewing';
      case 4:
        return 'Familiar';
      case 5:
        return 'Mastered';
      default:
        return 'Box $box';
    }
  }

  String _getBoxDescription(int box) {
    switch (box) {
      case 1:
        return 'Due immediately';
      case 2:
        return 'Review after 1 day';
      case 3:
        return 'Review after 3 days';
      case 4:
        return 'Review after 7 days';
      case 5:
        return 'Review after 21 days';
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
        return Colors.yellow.shade700;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getBoxIcon(int box) {
    switch (box) {
      case 1:
        return Icons.fiber_new;
      case 2:
        return Icons.school_outlined;
      case 3:
        return Icons.auto_stories_outlined;
      case 4:
        return Icons.thumb_up_outlined;
      case 5:
        return Icons.emoji_events_outlined;
      default:
        return Icons.inbox;
    }
  }

  void _navigateToBox(int boxNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BoxCardsScreen(boxNumber: boxNumber),
      ),
    ).then((_) => _loadBoxCounts());
  }

  @override
  Widget build(BuildContext context) {
    final totalCards = _boxCounts.values.fold(0, (sum, count) => sum + count);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leitner Boxes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Leitner System'),
                  content: const SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'The Leitner System is a learning method that uses spaced repetition.',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'How it works:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text('• Cards start in Box 1 (New)'),
                        Text('• Correct answers move cards to the next box'),
                        Text('• Incorrect answers move cards back to Box 1'),
                        Text('• Higher boxes have longer review intervals'),
                        SizedBox(height: 16),
                        Text(
                          'Review Intervals:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text('Box 1: Immediate'),
                        Text('Box 2: 1 day'),
                        Text('Box 3: 3 days'),
                        Text('Box 4: 7 days'),
                        Text('Box 5: 21 days'),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Got it'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBoxCounts,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Cards',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$totalCards',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Boxes',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    // Box cards
                    ...List.generate(5, (index) {
                      final boxNumber = index + 1;
                      final count = _boxCounts[boxNumber] ?? 0;
                      final color = _getBoxColor(boxNumber);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          elevation: 1,
                          child: InkWell(
                            onTap: () => _navigateToBox(boxNumber),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: color,
                                    width: 6,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _getBoxIcon(boxNumber),
                                      color: color,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Box $boxNumber',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    color: Colors.grey[600],
                                                  ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: color.withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                _getBoxTitle(boxNumber),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: color,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _getBoxDescription(boxNumber),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: Colors.grey[600],
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$count',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: color,
                                            ),
                                      ),
                                      Text(
                                        count == 1 ? 'card' : 'cards',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Colors.grey[600],
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                    color: Colors.grey[400],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                    // Progress visualization
                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Distribution',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            if (totalCards > 0)
                              Column(
                                children: List.generate(5, (index) {
                                  final boxNumber = index + 1;
                                  final count = _boxCounts[boxNumber] ?? 0;
                                  final percentage = totalCards > 0
                                      ? (count / totalCards * 100)
                                      : 0.0;
                                  final color = _getBoxColor(boxNumber);

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Box $boxNumber',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                            Text(
                                              '${percentage.toStringAsFixed(1)}%',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        LinearProgressIndicator(
                                          value: percentage / 100,
                                          backgroundColor:
                                              Colors.grey.withOpacity(0.2),
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  color),
                                          minHeight: 8,
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              )
                            else
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'No cards yet',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
