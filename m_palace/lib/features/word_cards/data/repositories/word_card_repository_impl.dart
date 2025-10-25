import '../../domain/entities/word_card.dart';
import '../../domain/repositories/word_card_repository.dart';
import '../datasources/word_card_local_datasource.dart';
import '../models/word_card_model.dart';

class WordCardRepositoryImpl implements WordCardRepository {
  final WordCardLocalDataSource _localDataSource;

  WordCardRepositoryImpl(this._localDataSource);

  @override
  Future<List<WordCard>> getAllWordCards(int userId) async {
    final wordCardModels = await _localDataSource.getAllWordCards(userId);
    return wordCardModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<WordCard> createWordCard(WordCard wordCard) async {
    final wordCardModel = WordCardModel.fromEntity(wordCard);
    final createdModel = await _localDataSource.createWordCard(wordCardModel);
    return createdModel.toEntity();
  }

  @override
  Future<WordCard> updateWordCard(WordCard wordCard) async {
    final wordCardModel = WordCardModel.fromEntity(wordCard);
    final updatedModel = await _localDataSource.updateWordCard(wordCardModel);
    return updatedModel.toEntity();
  }

  @override
  Future<void> deleteWordCard(String id) async {
    await _localDataSource.deleteWordCard(id);
  }

  @override
  Future<WordCard?> getWordCardById(String id) async {
    final wordCardModel = await _localDataSource.getWordCardById(id);
    return wordCardModel?.toEntity();
  }

  @override
  Future<List<WordCard>> getWordCardsForReview(int userId) async {
    final wordCardModels = await _localDataSource.getWordCardsForReview(userId);
    return wordCardModels.map((model) => model.toEntity()).toList();
  }
}
