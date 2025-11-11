import '../../data/models/card.dart';

class LeitnerScheduler {
  // Box intervals: 0d, 1d, 3d, 7d, 21d
  static final boxIntervals = [
    Duration.zero,
    Duration(days: 1),
    Duration(days: 3),
    Duration(days: 7),
    Duration(days: 21),
  ];

  static Card promote(Card card) {
    final newBox = (card.currentBox + 1).clamp(1, 5);
    final now = DateTime.now();
    final dueAt = now.add(boxIntervals[newBox - 1]);

    return card.copyWith(
      currentBox: newBox,
      lastReviewedAt: now,
      dueAt: dueAt,
      updatedAt: now,
    );
  }

  static Card demote(Card card) {
    final now = DateTime.now();
    final dueAt = now.add(boxIntervals[0]); // Reset to box 1 interval

    return card.copyWith(
      currentBox: 1,
      lastReviewedAt: now,
      dueAt: dueAt,
      updatedAt: now,
    );
  }
}
