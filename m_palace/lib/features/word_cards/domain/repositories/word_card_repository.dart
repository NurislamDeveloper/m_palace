import '../entities/word_card.dart';

abstract class WordCardRepository {
  Future<List<WordCard>> getAllWordCards(int userId);
  Future<WordCard> createWordCard(WordCard wordCard);
  Future<WordCard> updateWordCard(WordCard wordCard);
  Future<void> deleteWordCard(String id);
  Future<WordCard?> getWordCardById(String id);
  Future<List<WordCard>> getWordCardsForReview(int userId);
}
