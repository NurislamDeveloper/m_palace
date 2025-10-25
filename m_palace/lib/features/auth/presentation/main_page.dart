import 'package:flutter/material.dart';
import '../../main_navigation/presentation/pages/main_navigation_page.dart';

class MainPage extends StatelessWidget {
  final String userId;
  
  const MainPage({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return MainNavigationPage(userId: userId);
  }
}
