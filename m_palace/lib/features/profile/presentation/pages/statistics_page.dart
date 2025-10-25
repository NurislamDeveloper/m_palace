import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/localization_service.dart';
import '../../../word_cards/presentation/bloc/word_card_bloc.dart';
import '../../../word_cards/domain/entities/word_card.dart';

class StatisticsPage extends StatefulWidget {
  final String userId;

  const StatisticsPage({
    super.key,
    required this.userId,
  });

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  void initState() {
    super.initState();
    // Load word cards to calculate statistics
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WordCardBloc>().add(WordCardLoadRequested(widget.userId));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizationService().translate('statistics')),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: BlocBuilder<WordCardBloc, WordCardState>(
        builder: (context, state) {
          if (state is WordCardLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is WordCardLoaded) {
            return _buildStatisticsContent(context, state.wordCards);
          } else if (state is WordCardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Theme.of(context).colorScheme.error),
                  const SizedBox(height: 16),
                  Text(
                    LocalizationService().translate('error'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<WordCardBloc>().add(WordCardLoadRequested(widget.userId));
                    },
                    child: Text(LocalizationService().translate('retry')),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('Unknown state'));
        },
      ),
    );
  }

  Widget _buildStatisticsContent(BuildContext context, List<WordCard> wordCards) {
    final totalCards = wordCards.length;
    final learnedCards = wordCards.where((card) => card.isLearned).length;
    final needsReview = wordCards.where((card) => card.needsReview).length;
    final totalReviews = wordCards.fold(0, (sum, card) => sum + card.reviewCount);
    final averageReviews = totalCards > 0 ? (totalReviews / totalCards).round() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview Cards
          Text(
            LocalizationService().translate('overview'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildStatCard(
                context,
                LocalizationService().translate('total_cards'),
                totalCards.toString(),
                Icons.library_books,
                Theme.of(context).colorScheme.primary,
              ),
              _buildStatCard(
                context,
                LocalizationService().translate('learned_cards'),
                learnedCards.toString(),
                Icons.check_circle_outline,
                Colors.green,
              ),
              _buildStatCard(
                context,
                LocalizationService().translate('needs_review'),
                needsReview.toString(),
                Icons.schedule,
                Colors.orange,
              ),
              _buildStatCard(
                context,
                LocalizationService().translate('total_reviews'),
                totalReviews.toString(),
                Icons.repeat,
                Theme.of(context).colorScheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Learning Progress
          Text(
            LocalizationService().translate('learning_progress'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(LocalizationService().translate('learning_progress')),
                      Text('${(learnedCards / (totalCards > 0 ? totalCards : 1) * 100).round()}%'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: learnedCards / (totalCards > 0 ? totalCards : 1),
                    backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Recent Activity
          Text(
            LocalizationService().translate('recent_activity'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildActivityItem(
                    context,
                    Icons.add_circle_outline,
                    LocalizationService().translate('cards_created'),
                    totalCards.toString(),
                    Theme.of(context).colorScheme.primary,
                  ),
                  const Divider(),
                  _buildActivityItem(
                    context,
                    Icons.check_circle_outline,
                    LocalizationService().translate('cards_learned'),
                    learnedCards.toString(),
                    Colors.green,
                  ),
                  const Divider(),
                  _buildActivityItem(
                    context,
                    Icons.repeat,
                    LocalizationService().translate('average_reviews'),
                    averageReviews.toString(),
                    Theme.of(context).colorScheme.secondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Achievement Badges
          Text(
            LocalizationService().translate('achievements'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildAchievementBadge(
                context,
                Icons.star,
                LocalizationService().translate('first_card'),
                totalCards > 0,
                Colors.amber,
              ),
              _buildAchievementBadge(
                context,
                Icons.emoji_events,
                LocalizationService().translate('ten_cards'),
                totalCards >= 10,
                Colors.blue,
              ),
              _buildAchievementBadge(
                context,
                Icons.local_fire_department,
                LocalizationService().translate('learning_streak'),
                learnedCards >= 5,
                Colors.red,
              ),
              _buildAchievementBadge(
                context,
                Icons.school,
                LocalizationService().translate('master_learner'),
                learnedCards >= 20,
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(
    BuildContext context,
    IconData icon,
    String title,
    bool isUnlocked,
    Color color,
  ) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: isUnlocked ? color.withValues(alpha: 0.1) : Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnlocked ? color : Theme.of(context).colorScheme.outline,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 32,
            color: isUnlocked ? color : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isUnlocked ? color : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
