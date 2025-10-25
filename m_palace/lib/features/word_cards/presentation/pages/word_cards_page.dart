import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/localization_service.dart';
import '../bloc/word_card_bloc.dart';
import '../widgets/word_card_list.dart';
import '../widgets/add_word_card_dialog.dart';

class WordCardsPage extends StatefulWidget {
  final String userId;
  
  const WordCardsPage({
    super.key,
    required this.userId,
  });

  @override
  State<WordCardsPage> createState() => _WordCardsPageState();
}

class _WordCardsPageState extends State<WordCardsPage> {
  @override
  void initState() {
    super.initState();
    context.read<WordCardBloc>().add(WordCardLoadRequested(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizationService().translate('word_cards')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<WordCardBloc>().add(WordCardLoadRequested(widget.userId));
            },
          ),
        ],
      ),
      body: BlocConsumer<WordCardBloc, WordCardState>(
        listener: (context, state) {
          if (state is WordCardError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is WordCardOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            // Reload the list after successful operation
            context.read<WordCardBloc>().add(WordCardLoadRequested(widget.userId));
          }
        },
        builder: (context, state) {
          if (state is WordCardLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is WordCardLoaded) {
            if (state.wordCards.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.library_books_outlined,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      LocalizationService().translate('no_word_cards'),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      LocalizationService().translate('add_first_word_card'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              );
            }
            return WordCardList(
              wordCards: state.wordCards,
              onEdit: (wordCard) => _showAddWordCardDialog(context, wordCard),
              onDelete: (wordCardId) => _deleteWordCard(context, wordCardId),
            );
          } else if (state is WordCardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.red.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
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
          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddWordCardDialog(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddWordCardDialog(BuildContext context, dynamic wordCard) {
    final wordCardBloc = context.read<WordCardBloc>();
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: wordCardBloc,
        child: AddWordCardDialog(
          userId: widget.userId,
          wordCard: wordCard,
        ),
      ),
    );
  }

  void _deleteWordCard(BuildContext context, String wordCardId) {
    final wordCardBloc = context.read<WordCardBloc>();
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: wordCardBloc,
        child: AlertDialog(
          title: Text(LocalizationService().translate('delete_word_card')),
          content: Text(LocalizationService().translate('delete_word_card_confirmation')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizationService().translate('cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                wordCardBloc.add(WordCardDeleteRequested(wordCardId));
              },
              child: Text(
                LocalizationService().translate('delete'),
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
