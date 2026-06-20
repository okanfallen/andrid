import 'package:flutter/material.dart';

import 'package:idle_rpg/core/theme/app_theme.dart';
import 'package:idle_rpg/ui/screens/main_game_screen.dart';

class IdleRpgApp extends StatelessWidget {
  const IdleRpgApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Idle RPG',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainGameScreen(),
    );
  }
}
