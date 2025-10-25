import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/word_card.dart';
import '../../domain/repositories/word_card_repository.dart';

// Events
abstract class WordCardEvent extends Equatable {
  const WordCardEvent();

  @override
  List<Object?> get props => [];
}

class WordCardLoadRequested extends WordCardEvent {
  final String userId;
  
  const WordCardLoadRequested(this.userId);
  
  @override
  List<Object?> get props => [userId];
}

class WordCardCreateRequested extends WordCardEvent {
  final WordCard wordCard;
  
  const WordCardCreateRequested(this.wordCard);
  
  @override
  List<Object?> get props => [wordCard];
}

class WordCardUpdateRequested extends WordCardEvent {
  final WordCard wordCard;
  
  const WordCardUpdateRequested(this.wordCard);
  
  @override
  List<Object?> get props => [wordCard];
}

class WordCardDeleteRequested extends WordCardEvent {
  final String wordCardId;
  
  const WordCardDeleteRequested(this.wordCardId);
  
  @override
  List<Object?> get props => [wordCardId];
}

class WordCardReviewRequested extends WordCardEvent {
  final String wordCardId;
  final bool isCorrect;
  
  const WordCardReviewRequested(this.wordCardId, this.isCorrect);
  
  @override
  List<Object?> get props => [wordCardId, isCorrect];
}

// States
abstract class WordCardState extends Equatable {
  const WordCardState();

  @override
  List<Object?> get props => [];
}

class WordCardInitial extends WordCardState {}

class WordCardLoading extends WordCardState {}

class WordCardLoaded extends WordCardState {
  final List<WordCard> wordCards;
  
  const WordCardLoaded(this.wordCards);
  
  @override
  List<Object?> get props => [wordCards];
}

class WordCardError extends WordCardState {
  final String message;
  
  const WordCardError(this.message);
  
  @override
  List<Object?> get props => [message];
}

class WordCardOperationSuccess extends WordCardState {
  final String message;
  
  const WordCardOperationSuccess(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class WordCardBloc extends Bloc<WordCardEvent, WordCardState> {
  final WordCardRepository _repository;

  WordCardBloc(this._repository) : super(WordCardInitial()) {
    on<WordCardLoadRequested>(_onLoadRequested);
    on<WordCardCreateRequested>(_onCreateRequested);
    on<WordCardUpdateRequested>(_onUpdateRequested);
    on<WordCardDeleteRequested>(_onDeleteRequested);
    on<WordCardReviewRequested>(_onReviewRequested);
  }

  Future<void> _onLoadRequested(
    WordCardLoadRequested event,
    Emitter<WordCardState> emit,
  ) async {
    try {
      emit(WordCardLoading());
      final wordCards = await _repository.getAllWordCards(int.parse(event.userId));
      emit(WordCardLoaded(wordCards));
    } catch (e) {
      emit(WordCardError('Failed to load word cards: $e'));
    }
  }

  Future<void> _onCreateRequested(
    WordCardCreateRequested event,
    Emitter<WordCardState> emit,
  ) async {
    try {
      await _repository.createWordCard(event.wordCard);
      emit(const WordCardOperationSuccess('Word card created successfully'));
    } catch (e) {
      emit(WordCardError('Failed to create word card: $e'));
    }
  }

  Future<void> _onUpdateRequested(
    WordCardUpdateRequested event,
    Emitter<WordCardState> emit,
  ) async {
    try {
      await _repository.updateWordCard(event.wordCard);
      emit(const WordCardOperationSuccess('Word card updated successfully'));
    } catch (e) {
      emit(WordCardError('Failed to update word card: $e'));
    }
  }

  Future<void> _onDeleteRequested(
    WordCardDeleteRequested event,
    Emitter<WordCardState> emit,
  ) async {
    try {
      await _repository.deleteWordCard(event.wordCardId);
      emit(const WordCardOperationSuccess('Word card deleted successfully'));
    } catch (e) {
      emit(WordCardError('Failed to delete word card: $e'));
    }
  }

  Future<void> _onReviewRequested(
    WordCardReviewRequested event,
    Emitter<WordCardState> emit,
  ) async {
    try {
      final wordCard = await _repository.getWordCardById(event.wordCardId);
      if (wordCard != null) {
        final updatedWordCard = wordCard.copyWith(
          lastReviewed: DateTime.now(),
          reviewCount: wordCard.reviewCount + 1,
          learningDate: _calculateNextReviewDate(wordCard, event.isCorrect),
          isLearned: event.isCorrect && wordCard.reviewCount >= 3,
        );
        
        await _repository.updateWordCard(updatedWordCard);
        emit(const WordCardOperationSuccess('Review completed'));
      }
    } catch (e) {
      emit(WordCardError('Failed to complete review: $e'));
    }
  }

  DateTime _calculateNextReviewDate(WordCard wordCard, bool isCorrect) {
    final now = DateTime.now();
    
    if (!isCorrect) {
      // If incorrect, review again in 1 day
      return now.add(const Duration(days: 1));
    }
    
    // Spaced repetition intervals
    final intervals = [1, 3, 7, 14, 30]; // days
    final intervalIndex = wordCard.reviewCount.clamp(0, intervals.length - 1);
    final daysToAdd = intervals[intervalIndex];
    
    return now.add(Duration(days: daysToAdd));
  }
}
