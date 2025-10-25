import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/database_constants.dart';
import '../../../../core/utils/security_utils.dart';
import '../models/user_model.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  Future<User?> login(String email, String password) async {
    try {
      print('AuthRepository: Attempting login for email: $email');
      // Debug: Check all users in database
      await _databaseHelper.getAllUsers();
      await _databaseHelper.verifyDatabasePersistence();
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        DatabaseConstants.userTable,
        where: '${DatabaseConstants.email} = ?',
        whereArgs: [email],
      );

      print('AuthRepository: Found ${maps.length} users with email: $email');
      
      if (maps.isEmpty) {
        print('AuthRepository: No user found with email: $email');
        return null;
      }

      final userModel = UserModel.fromMap(maps.first);
      print('AuthRepository: User found - ID: ${userModel.id}, Email: ${userModel.email}');
      
      // Verify password
      final isPasswordValid = SecurityUtils.verifyPassword(password, userModel.passwordHash, userModel.salt);
      print('AuthRepository: Password verification result: $isPasswordValid');
      
      if (isPasswordValid) {
        print('AuthRepository: Login successful for user: ${userModel.email}');
        return userModel;
      }
      
      print('AuthRepository: Password verification failed');
      return null;
    } catch (e) {
      print('AuthRepository: Login error: $e');
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<User> register(String name, String email, String password) async {
    try {
      print('AuthRepository: Attempting registration for email: $email');
      final db = await _databaseHelper.database;
      
      // Check if user already exists
      final existingUser = await db.query(
        DatabaseConstants.userTable,
        where: '${DatabaseConstants.email} = ?',
        whereArgs: [email],
      );

      if (existingUser.isNotEmpty) {
        print('AuthRepository: User already exists with email: $email');
        throw Exception('User with this email already exists');
      }

      // Generate salt and hash password
      final salt = SecurityUtils.generateSalt();
      final passwordHash = SecurityUtils.hashPassword(password, salt);
      final now = DateTime.now();

      print('AuthRepository: Generated salt: $salt');
      print('AuthRepository: Generated password hash: $passwordHash');

      final userModel = UserModel(
        name: name,
        email: email,
        passwordHash: passwordHash,
        salt: salt,
        createdAt: now,
        updatedAt: now,
      );

      final id = await db.insert(
        DatabaseConstants.userTable,
        userModel.toMap(),
      );

      print('AuthRepository: User registered successfully with ID: $id');
      return userModel.copyWith(id: id);
    } catch (e) {
      print('AuthRepository: Registration error: $e');
      throw Exception('Registration failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    // For now, just clear any cached user data
    // In a real app, you might want to clear tokens, etc.
  }

  @override
  Future<User?> getCurrentUser() async {
    // For simplicity, we'll return null here
    // In a real app, you might store the current user ID in SharedPreferences
    // and retrieve the user from the database
    return null;
  }

  @override
  Future<void> changePassword(int userId, String currentPassword, String newPassword) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get current user data
      final List<Map<String, dynamic>> maps = await db.query(
        DatabaseConstants.userTable,
        where: '${DatabaseConstants.id} = ?',
        whereArgs: [userId],
      );

      if (maps.isEmpty) {
        throw Exception('User not found');
      }

      final userModel = UserModel.fromMap(maps.first);
      
      // Verify current password
      if (!SecurityUtils.verifyPassword(currentPassword, userModel.passwordHash, userModel.salt)) {
        throw Exception('Current password is incorrect');
      }

      // Generate new salt and hash for new password
      final newSalt = SecurityUtils.generateSalt();
      final newPasswordHash = SecurityUtils.hashPassword(newPassword, newSalt);

      // Update user
      await db.update(
        DatabaseConstants.userTable,
        {
          DatabaseConstants.passwordHash: newPasswordHash,
          DatabaseConstants.salt: newSalt,
          DatabaseConstants.updatedAt: DateTime.now().millisecondsSinceEpoch,
        },
        where: '${DatabaseConstants.id} = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      throw Exception('Password change failed: $e');
    }
  }

  @override
  Future<void> deleteAccount(int userId) async {
    try {
      final db = await _databaseHelper.database;
      
      // Delete user (cascade will delete associated word cards)
      await db.delete(
        DatabaseConstants.userTable,
        where: '${DatabaseConstants.id} = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      throw Exception('Account deletion failed: $e');
    }
  }
}
