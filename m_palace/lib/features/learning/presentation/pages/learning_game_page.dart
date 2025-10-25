import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/localization_service.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../word_cards/domain/entities/word_card.dart';
import '../../../word_cards/presentation/bloc/word_card_bloc.dart';


class LearningGamePage extends StatefulWidget {
  final String userId;
  
  const LearningGamePage({
    super.key,
    required this.userId,
  });

  @override
  State<LearningGamePage> createState() => _LearningGamePageState();
}

class _LearningGamePageState extends State<LearningGamePage> {
  List<WordCard> _reviewCards = [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  int _correctAnswers = 0;
  int _totalAnswers = 0;

  @override
  void initState() {
    super.initState();
    _loadReviewCards();
  }

  Future<void> _loadReviewCards() async {
    // For now, we'll simulate getting review cards
    // In a real implementation, you'd call the repository
    setState(() {
      _reviewCards = []; // This would be populated from the repository
      _currentIndex = 0;
      _showAnswer = false;
      _correctAnswers = 0;
      _totalAnswers = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizationService().translate('learning_game')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReviewCards,
          ),
        ],
      ),
      body: _reviewCards.isEmpty
          ? _buildEmptyState()
          : _buildGameContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            LocalizationService().translate('no_cards_to_review'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            LocalizationService().translate('add_more_cards'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(LocalizationService().translate('back_to_cards')),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent() {
    final currentCard = _reviewCards[_currentIndex];
    final progress = (_currentIndex + 1) / _reviewCards.length;
    
    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Theme.of(context).colorScheme.surface,
        ),
        
        // Progress text
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_currentIndex + 1} / ${_reviewCards.length}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '${LocalizationService().translate('score')}: $_correctAnswers/$_totalAnswers',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        
        // Card content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Word
                    Text(
                      currentCard.word,
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Answer section
                    if (_showAnswer) ...[
                      Text(
                        LocalizationService().translate('definition'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentCard.definition,
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      
                      if (currentCard.palaceLocation != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  currentCard.palaceLocation!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 32),
                      
                      // Answer buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _answerQuestion(false),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(LocalizationService().translate('incorrect')),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _answerQuestion(true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(LocalizationService().translate('correct')),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // Show answer button
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _showAnswer = true;
                          });
                        },
                        child: Text(LocalizationService().translate('show_answer')),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _answerQuestion(bool isCorrect) {
    setState(() {
      _totalAnswers++;
      if (isCorrect) {
        _correctAnswers++;
      }
      
      // Record the answer in the BLoC
      context.read<WordCardBloc>().add(
        WordCardReviewRequested(_reviewCards[_currentIndex].id.toString(), isCorrect),
      );
      
      // Move to next card or finish
      if (_currentIndex < _reviewCards.length - 1) {
        _currentIndex++;
        _showAnswer = false;
      } else {
        _showGameComplete();
      }
    });
  }

  void _showGameComplete() {
    final score = _totalAnswers > 0 ? (_correctAnswers / _totalAnswers * 100).round() : 0;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(LocalizationService().translate('game_complete')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${LocalizationService().translate('score')}: $score%'),
            Text('${LocalizationService().translate('correct_answers')}: $_correctAnswers/$_totalAnswers'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to main page
            },
            child: Text(LocalizationService().translate('done')),
          ),
        ],
      ),
    );
  }
}
