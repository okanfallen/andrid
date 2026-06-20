# Idle RPG

A scalable, long-term Idle RPG foundation built with **Flutter**, **Flame Engine**, and **Riverpod**.

> **Status:** Project architecture only. No gameplay implemented yet.

## Tech Stack

- **Flutter** — UI framework
- **Flame** — 2D game engine
- **Riverpod** — State management + dependency injection
- **Clean Architecture** — `core`, `data`, `domain`, `features`, `game`, `ui`

## Folder Structure

```
lib/
  core/        # Constants, theme, utilities, errors, AssetManager
  data/        # Data sources, models, repository implementations, SaveManager
  domain/      # Entities, repository interfaces, use cases
  features/    # Per-feature managers (Hero, Enemy, Stage, Currency, Save)
  game/        # Flame game class, components, scenes
  ui/          # Screens, widgets, routing, app entry
  main.dart
```

## Managers

- `AssetManager` — loads images, sprites, audio, and data files
- `SaveManager` — persists and restores game state
- `HeroManager` — manages hero data and progression
- `EnemyManager` — manages enemy data and spawning logic
- `StageManager` — manages stage/world progression
- `CurrencyManager` — manages gold and other currencies

## Getting Started

After installing Flutter, run:

```bash
flutter pub get
flutter run
```

## Code Generation

This project uses `build_runner` for Riverpod and data model generation:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```
