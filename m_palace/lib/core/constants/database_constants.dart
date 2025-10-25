class DatabaseConstants {
  static const String databaseName = 'memory_palace.db';
  static const int databaseVersion = 1;

  // Table names
  static const String userTable = 'users';
  static const String wordCardTable = 'word_cards';

  // User table columns
  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String passwordHash = 'password_hash';
  static const String salt = 'salt';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';

  // WordCard table columns
  static const String userId = 'user_id';
  static const String word = 'word';
  static const String definition = 'definition';
  static const String imagePath = 'image_path';
  static const String palaceLocation = 'palace_location';
  static const String exampleSentences = 'example_sentences';
  static const String lastReviewed = 'last_reviewed';
  static const String learningDate = 'learning_date';
  static const String isLearned = 'is_learned';
  static const String reviewCount = 'review_count';
}

