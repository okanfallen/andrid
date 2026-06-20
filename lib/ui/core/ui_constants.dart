import 'package:flutter/material.dart';
import 'package:idle_rpg/domain/domain.dart';

class UiConstants {
  UiConstants._();

  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 250);
  static const Duration animationSlow = Duration(milliseconds: 400);

  static const double borderRadius = 16;
  static const double borderRadiusSmall = 10;
  static const double cardPadding = 14;
  static const double panelPadding = 16;
}

class GameColors {
  GameColors._();

  static const background = Color(0xFF0F0F1A);
  static const panel = Color(0xFF1A1A2E);
  static const panelLight = Color(0xFF252542);
  static const border = Color(0x33FFFFFF);
  static const gold = Color(0xFFFFD700);
  static const gems = Color(0xFF00E5FF);
  static const souls = Color(0xFF9C27B0);

  static const common = Color(0xFFB0B0B0);
  static const uncommon = Color(0xFF4CAF50);
  static const rare = Color(0xFF2196F3);
  static const epic = Color(0xFF9C27B0);
  static const legendary = Color(0xFFFF9800);
  static const radiant = Color(0xFFF44336);

  static Color rarityColor(Rarity rarity) => switch (rarity) {
    Rarity.common => common,
    Rarity.uncommon => uncommon,
    Rarity.rare => rare,
    Rarity.epic => epic,
    Rarity.legendary => legendary,
    Rarity.radiant => radiant,
  };
}

class GameStyles {
  GameStyles._();

  static TextStyle title(BuildContext context) => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const subtitle = TextStyle(
    fontSize: 13,
    color: Colors.white70,
  );

  static const stat = TextStyle(
    fontSize: 12,
    color: Colors.white70,
  );

  static const statValue = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const button = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const small = TextStyle(
    fontSize: 10,
    color: Colors.white54,
  );
}

Color rarityColor(Rarity rarity) => GameColors.rarityColor(rarity);
