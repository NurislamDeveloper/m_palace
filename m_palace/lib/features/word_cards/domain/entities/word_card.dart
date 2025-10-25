class WordCard {
  final int? id;
  final int userId;
  final String word;
  final String definition;
  final String? imagePath;
  final String? palaceLocation;
  final String? exampleSentences;
  final DateTime createdAt;
  final DateTime? lastReviewed;
  final DateTime? learningDate;
  final bool isLearned;
  final int reviewCount;

  const WordCard({
    this.id,
    required this.userId,
    required this.word,
    required this.definition,
    this.imagePath,
    this.palaceLocation,
    this.exampleSentences,
    required this.createdAt,
    this.lastReviewed,
    this.learningDate,
    this.isLearned = false,
    this.reviewCount = 0,
  });

  WordCard copyWith({
    int? id,
    int? userId,
    String? word,
    String? definition,
    String? imagePath,
    String? palaceLocation,
    String? exampleSentences,
    DateTime? createdAt,
    DateTime? lastReviewed,
    DateTime? learningDate,
    bool? isLearned,
    int? reviewCount,
  }) {
    return WordCard(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      word: word ?? this.word,
      definition: definition ?? this.definition,
      imagePath: imagePath ?? this.imagePath,
      palaceLocation: palaceLocation ?? this.palaceLocation,
      exampleSentences: exampleSentences ?? this.exampleSentences,
      createdAt: createdAt ?? this.createdAt,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      learningDate: learningDate ?? this.learningDate,
      isLearned: isLearned ?? this.isLearned,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  /// Calculate days to learn this word
  int get daysToLearn {
    if (learningDate == null) return 0;
    return learningDate!.difference(createdAt).inDays;
  }

  /// Check if this card needs review based on spaced repetition
  bool get needsReview {
    if (isLearned) return false;
    if (lastReviewed == null) return true;
    
    // Simple spaced repetition: review after 1, 3, 7, 14, 30 days
    final daysSinceReview = DateTime.now().difference(lastReviewed!).inDays;
    final intervals = [1, 3, 7, 14, 30];
    
    if (reviewCount >= intervals.length) {
      return daysSinceReview >= 30; // After 30 days, review every 30 days
    }
    
    return daysSinceReview >= intervals[reviewCount];
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordCard &&
        other.id == id &&
        other.userId == userId &&
        other.word == word &&
        other.definition == definition &&
        other.imagePath == imagePath &&
        other.palaceLocation == palaceLocation &&
        other.exampleSentences == exampleSentences &&
        other.createdAt == createdAt &&
        other.lastReviewed == lastReviewed &&
        other.learningDate == learningDate &&
        other.isLearned == isLearned &&
        other.reviewCount == reviewCount;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        word.hashCode ^
        definition.hashCode ^
        imagePath.hashCode ^
        palaceLocation.hashCode ^
        exampleSentences.hashCode ^
        createdAt.hashCode ^
        lastReviewed.hashCode ^
        learningDate.hashCode ^
        isLearned.hashCode ^
        reviewCount.hashCode;
  }

  @override
  String toString() {
    return 'WordCard(id: $id, userId: $userId, word: $word, definition: $definition, isLearned: $isLearned, reviewCount: $reviewCount)';
  }
}

