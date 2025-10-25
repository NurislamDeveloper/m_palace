import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/localization_service.dart';
import '../../../../core/theme/theme_bloc.dart';
import '../../../word_cards/presentation/pages/word_cards_page.dart';
import '../../../word_cards/presentation/bloc/word_card_bloc.dart';
import '../../../word_cards/data/repositories/word_card_repository_impl.dart';
import '../../../word_cards/data/datasources/word_card_local_datasource.dart';
import '../../../../core/database/database_helper.dart';
import '../../../learning/presentation/pages/learning_game_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../profile/presentation/pages/statistics_page.dart';
import '../../../profile/presentation/bloc/user_bloc.dart';

class MainNavigationPage extends StatefulWidget {
  final String userId;
  
  const MainNavigationPage({
    super.key,
    required this.userId,
  });

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;
  
  late final WordCardBloc _wordCardBloc;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _wordCardBloc = WordCardBloc(
      WordCardRepositoryImpl(
        WordCardLocalDataSourceImpl(DatabaseHelper()),
      ),
    );
    
    _pages = [
      BlocProvider.value(
        value: _wordCardBloc,
        child: WordCardsPage(userId: widget.userId),
      ),
      LearningGamePage(userId: widget.userId),
      BlocProvider.value(
        value: _wordCardBloc,
        child: StatisticsPage(userId: widget.userId),
      ),
      BlocProvider(
        create: (context) => UserBloc(DatabaseHelper()),
        child: ProfilePage(userId: widget.userId),
      ),
    ];
  }

  @override
  void dispose() {
    _wordCardBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeBloc(),
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.library_books),
              label: LocalizationService().translate('word_cards'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.school),
              label: LocalizationService().translate('learn'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.analytics),
              label: LocalizationService().translate('statistics'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: LocalizationService().translate('profile'),
            ),
          ],
        ),
      ),
    );
  }
}
