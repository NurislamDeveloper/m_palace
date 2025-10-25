import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

// Events
abstract class ThemeEvent {}

class ThemeChanged extends ThemeEvent {
  final AppThemeMode mode;
  ThemeChanged(this.mode);
}

class ThemeLoadRequested extends ThemeEvent {}

// States
abstract class ThemeState {}

class ThemeInitial extends ThemeState {}

class ThemeLoaded extends ThemeState {
  final AppThemeMode currentMode;
  ThemeLoaded(this.currentMode);
}

// BLoC
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  static const String _themeKey = 'theme_mode';

  ThemeBloc() : super(ThemeInitial()) {
    on<ThemeLoadRequested>(_onThemeLoadRequested);
    on<ThemeChanged>(_onThemeChanged);
  }

  Future<void> _onThemeLoadRequested(
    ThemeLoadRequested event,
    Emitter<ThemeState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_themeKey) ?? 0;
      final mode = AppThemeMode.values[themeIndex];
      emit(ThemeLoaded(mode));
    } catch (e) {
      emit(ThemeLoaded(AppThemeMode.light));
    }
  }

  Future<void> _onThemeChanged(
    ThemeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, event.mode.index);
      emit(ThemeLoaded(event.mode));
    } catch (e) {
      // Handle error silently or emit error state
    }
  }
}

