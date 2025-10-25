import '../../domain/entities/word_card.dart';

class WordCardModel extends WordCard {
  const WordCardModel({
    super.id,
    required super.userId,
    required super.word,
    required super.definition,
    super.imagePath,
    super.palaceLocation,
    super.exampleSentences,
    required super.createdAt,
    super.lastReviewed,
    super.learningDate,
    super.isLearned = false,
    super.reviewCount = 0,
  });

  factory WordCardModel.fromEntity(WordCard wordCard) {
    return WordCardModel(
      id: wordCard.id,
      userId: wordCard.userId,
      word: wordCard.word,
      definition: wordCard.definition,
      imagePath: wordCard.imagePath,
      palaceLocation: wordCard.palaceLocation,
      exampleSentences: wordCard.exampleSentences,
      createdAt: wordCard.createdAt,
      lastReviewed: wordCard.lastReviewed,
      learningDate: wordCard.learningDate,
      isLearned: wordCard.isLearned,
      reviewCount: wordCard.reviewCount,
    );
  }

  factory WordCardModel.fromMap(Map<String, dynamic> map) {
    return WordCardModel(
      id: map['id']?.toInt(),
      userId: map['user_id']?.toInt() ?? 0,
      word: map['word'] ?? '',
      definition: map['definition'] ?? '',
      imagePath: map['image_path'],
      palaceLocation: map['palace_location'],
      exampleSentences: map['example_sentences'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      lastReviewed: map['last_reviewed'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['last_reviewed'])
          : null,
      learningDate: map['learning_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['learning_date'])
          : null,
      isLearned: (map['is_learned'] ?? 0) == 1,
      reviewCount: map['review_count']?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'word': word,
      'definition': definition,
      'image_path': imagePath,
      'palace_location': palaceLocation,
      'example_sentences': exampleSentences,
      'created_at': createdAt.millisecondsSinceEpoch,
      'last_reviewed': lastReviewed?.millisecondsSinceEpoch,
      'learning_date': learningDate?.millisecondsSinceEpoch,
      'is_learned': isLearned ? 1 : 0,
      'review_count': reviewCount,
    };
  }

  WordCard toEntity() {
    return WordCard(
      id: id,
      userId: userId,
      word: word,
      definition: definition,
      imagePath: imagePath,
      palaceLocation: palaceLocation,
      exampleSentences: exampleSentences,
      createdAt: createdAt,
      lastReviewed: lastReviewed,
      learningDate: learningDate,
      isLearned: isLearned,
      reviewCount: reviewCount,
    );
  }
}

