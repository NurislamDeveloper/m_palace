import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/database_constants.dart';
import '../models/word_card_model.dart';

abstract class WordCardLocalDataSource {
  Future<List<WordCardModel>> getAllWordCards(int userId);
  Future<WordCardModel> createWordCard(WordCardModel wordCard);
  Future<WordCardModel> updateWordCard(WordCardModel wordCard);
  Future<void> deleteWordCard(String id);
  Future<WordCardModel?> getWordCardById(String id);
  Future<List<WordCardModel>> getWordCardsForReview(int userId);
}

class WordCardLocalDataSourceImpl implements WordCardLocalDataSource {
  final DatabaseHelper _databaseHelper;

  WordCardLocalDataSourceImpl(this._databaseHelper);

  @override
  Future<List<WordCardModel>> getAllWordCards(int userId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.wordCardTable,
      where: '${DatabaseConstants.userId} = ?',
      whereArgs: [userId],
      orderBy: '${DatabaseConstants.createdAt} DESC',
    );

    return maps.map((map) => WordCardModel.fromMap(map)).toList();
  }

  @override
  Future<WordCardModel> createWordCard(WordCardModel wordCard) async {
    final db = await _databaseHelper.database;
    await db.insert(
      DatabaseConstants.wordCardTable,
      wordCard.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return wordCard;
  }

  @override
  Future<WordCardModel> updateWordCard(WordCardModel wordCard) async {
    final db = await _databaseHelper.database;
    await db.update(
      DatabaseConstants.wordCardTable,
      wordCard.toMap(),
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [wordCard.id],
    );
    return wordCard;
  }

  @override
  Future<void> deleteWordCard(String id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      DatabaseConstants.wordCardTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<WordCardModel?> getWordCardById(String id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.wordCardTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return WordCardModel.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<List<WordCardModel>> getWordCardsForReview(int userId) async {
    final db = await _databaseHelper.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.wordCardTable,
      where: '${DatabaseConstants.userId} = ? AND ${DatabaseConstants.learningDate} <= ?',
      whereArgs: [userId, now],
      orderBy: '${DatabaseConstants.learningDate} ASC',
    );

    return maps.map((map) => WordCardModel.fromMap(map)).toList();
  }
}
