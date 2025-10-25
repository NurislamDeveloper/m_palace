import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/database_constants.dart';

// Events
abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class UserLoadRequested extends UserEvent {
  final String userId;
  
  const UserLoadRequested(this.userId);
  
  @override
  List<Object?> get props => [userId];
}

// States
abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final User user;
  
  const UserLoaded(this.user);
  
  @override
  List<Object?> get props => [user];
}

class UserError extends UserState {
  final String message;
  
  const UserError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class UserBloc extends Bloc<UserEvent, UserState> {
  final DatabaseHelper _databaseHelper;

  UserBloc(this._databaseHelper) : super(UserInitial()) {
    on<UserLoadRequested>(_onLoadRequested);
  }

  Future<void> _onLoadRequested(
    UserLoadRequested event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(UserLoading());
      print('UserBloc: Loading user with ID: ${event.userId}');
      
      // Get user from database by ID
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        DatabaseConstants.userTable,
        where: '${DatabaseConstants.id} = ?',
        whereArgs: [int.parse(event.userId)],
      );

      if (maps.isEmpty) {
        emit(UserError('User not found'));
        return;
      }

      final userModel = UserModel.fromMap(maps.first);
      print('UserBloc: User loaded successfully: ${userModel.email}');
      emit(UserLoaded(userModel));
    } catch (e) {
      print('UserBloc: Error loading user: $e');
      emit(UserError('Failed to load user: $e'));
    }
  }
}
