import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/achievement.dart';
import '../models/flashcard.dart';
import '../models/review_grade.dart';
import '../providers/library_provider.dart';
import '../providers/progress_provider.dart';
import '../utils/category_style.dart';
import '../widgets/flip_card.dart';
import '../widgets/grade_buttons.dart';

/// A study session: shows due cards one by one.
///
/// StatefulWidget because the session has its own temporary state:
/// which cards are left, is the answer visible, XP earned so far.
class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, required this.deckId});

  final String deckId;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  /// Ids of the cards still waiting in this session.
  late final List<String> _queue;
  int _totalCards = 0;
  int _reviewedCount = 0;
  int _sessionXp = 0;
  bool _showAnswer = false;

  @override
  void initState() {
    super.initState();
    // context.read in initState: take a snapshot once, no rebuilds needed.
    final dueCards = context.read<LibraryProvider>().dueCards(widget.deckId);
    _queue = dueCards.map((card) => card.id).toList();
    _totalCards = _queue.length;
  }

  void _flipCard() {
    setState(() {
      _showAnswer = !_showAnswer;
    });
  }

  void _gradeCard(Flashcard card, ReviewGrade grade) {
    // 1. Save the answer -> LibraryProvider notifies, the Library tab
    //    badge with the due count updates automatically.
    context.read<LibraryProvider>().reviewCard(widget.deckId, card.id, grade);

    // 2. Give XP and check achievements.
    final unlocked = context.read<ProgressProvider>().recordReview(grade);
    unlocked.forEach(_celebrate);

    // 3. Move to the next card.
    setState(() {
      _queue.removeAt(0);
      // "Again" = forgot it -> put the card at the end to see it again.
      if (grade == ReviewGrade.again) _queue.add(card.id);
      _reviewedCount++;
      _sessionXp += grade.xp;
      _showAnswer = false;
    });
  }

  void _celebrate(Achievement achievement) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        // Lift the message above the answer buttons so it never blocks them.
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        content: Row(
          children: [
            Icon(achievement.icon, color: Colors.amber),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Achievement unlocked: ${achievement.title}!'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<LibraryProvider>().deckById(widget.deckId);
    final title = CategoryStyle.of(widget.deckId).title;

    // Find the current card (the first id in the queue).
    Flashcard? currentCard;
    if (deck != null && _queue.isNotEmpty) {
      for (final card in deck.cards) {
        if (card.id == _queue.first) currentCard = card;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '+$_sessionXp XP',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: currentCard == null
            ? _SessionComplete(
                reviewedCount: _reviewedCount,
                earnedXp: _sessionXp,
              )
            : _buildStudyView(currentCard),
      ),
    );
  }

  Widget _buildStudyView(Flashcard card) {
    final textTheme = Theme.of(context).textTheme;
    final progress = _totalCards == 0
        ? 0.0
        : (_totalCards - _queue.length) / _totalCards;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progress, minHeight: 8),
          ),
          const SizedBox(height: 8),
          Text(
            '${_queue.length} cards left',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          // Expanded: the card takes all the free space between the
          // progress bar and the buttons, on any screen size.
          Expanded(
            child: FlipCard(
              showBack: _showAnswer,
              onTap: _flipCard,
              front: _CardFront(card: card),
              back: _CardBack(card: card),
            ),
          ),
          const SizedBox(height: 16),
          if (_showAnswer)
            GradeButtons(
              card: card,
              onGrade: (grade) => _gradeCard(card, grade),
            )
          else
            FilledButton(
              onPressed: _flipCard,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Show answer'),
            ),
        ],
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.help_outline, size: 40),
        const SizedBox(height: 16),
        Text(
          card.question,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (card.hint != null) ...[
          const SizedBox(height: 16),
          Text(
            '💡 ${card.hint}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 24),
        Text('Tap to flip', style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lightbulb, size: 40, color: Colors.amber),
        const SizedBox(height: 16),
        Text(
          card.answer,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (card.explanation != null) ...[
          const SizedBox(height: 16),
          Text(
            card.explanation!,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

class _SessionComplete extends StatelessWidget {
  const _SessionComplete({required this.reviewedCount, required this.earnedXp});

  final int reviewedCount;
  final int earnedXp;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 96, color: Colors.amber),
            const SizedBox(height: 16),
            Text('Session complete!', style: textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'You reviewed $reviewedCount cards and earned $earnedXp XP.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              // canPop is false when the screen was opened by a deep link.
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/'),
              icon: const Icon(Icons.check),
              label: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
