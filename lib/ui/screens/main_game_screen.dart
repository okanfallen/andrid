import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';
import 'package:idle_rpg/ui/tabs/achievements_tab.dart';
import 'package:idle_rpg/ui/tabs/bag_tab.dart';
import 'package:idle_rpg/ui/tabs/heroes_tab.dart';
import 'package:idle_rpg/ui/tabs/rebirth_tab.dart';
import 'package:idle_rpg/ui/tabs/shop_tab.dart';
import 'package:idle_rpg/ui/tabs/upgrades_tab.dart';
import 'package:idle_rpg/ui/widgets/battle_arena_widget.dart';
import 'package:idle_rpg/ui/screens/battle_pass_screen.dart';
import 'package:idle_rpg/ui/screens/daily_login_rewards_screen.dart';
import 'package:idle_rpg/ui/screens/online_rewards_screen.dart';
import 'package:idle_rpg/ui/widgets/floating_menu_button.dart';
import 'package:idle_rpg/ui/widgets/offline_rewards_dialog.dart';
import 'package:idle_rpg/ui/widgets/quest_button.dart';
import 'package:idle_rpg/ui/widgets/resource_bar.dart';
import 'package:idle_rpg/ui/widgets/settings_popup.dart';

class MainGameScreen extends ConsumerStatefulWidget {
  const MainGameScreen({super.key});

  @override
  ConsumerState<MainGameScreen> createState() => _MainGameScreenState();
}

class _MainGameScreenState extends ConsumerState<MainGameScreen> {
  int _selectedTab = 0;
  Timer? _onlineRewardsTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(saveManagerProvider.notifier).startAutoSave();
      ref.read(playerStatsManagerProvider.notifier).startPlayTimer();
      _startOnlineRewardsTimer();
    });
  }

  @override
  void dispose() {
    _onlineRewardsTimer?.cancel();
    super.dispose();
  }

  void _startOnlineRewardsTimer() {
    _onlineRewardsTimer?.cancel();
    _onlineRewardsTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => ref.read(onlineRewardsManagerProvider.notifier).tick(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyManagerProvider);
    final stage = ref.watch(stageManagerProvider);
    final stageValue = stage.valueOrNull;

    ref.listen(saveManagerProvider, (previous, next) {
      final save = next.valueOrNull;
      if (save != null) {
        ref.read(offlineRewardsManagerProvider.notifier).calculate(save);
        ref.read(dailyQuestsManagerProvider.notifier).load(save.dailyQuests);
      }
    });

    ref.listen(offlineRewardsManagerProvider, (previous, next) {
      final rewards = next.valueOrNull;
      final settings = ref.read(settingsManagerProvider).valueOrNull;
      if (rewards != null &&
          !rewards.claimed &&
          rewards.duration.inMinutes >= 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (settings != null && !settings.lootPopupsEnabled) {
            ref.read(offlineRewardsManagerProvider.notifier).claim();
            return;
          }
          showDialog(
            context: context,
            builder: (_) => const OfflineRewardsDialog(),
            barrierDismissible: false,
          );
        });
      }
    });

    return Scaffold(
      backgroundColor: GameColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ResourceBar(
              gold: currency.valueOrNull?.gold ?? 0,
              gems: currency.valueOrNull?.gems ?? 0,
              souls: currency.valueOrNull?.souls ?? 0,
            ),
            Expanded(
              flex: 55,
              child: Stack(
                children: [
                  const BattleArenaWidget(),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: _LeftSideMenu(
                      onLoginRewards: () => _showDailyLoginRewards(context),
                      onOnlineRewards: () => _showOnlineRewards(context),
                      onEvents: () => _showFeatureDialog(context, 'Events'),
                      onBattlePass: () => _showBattlePass(context),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: _RightSideMenu(
                      onWeaponDex: () => _showFeatureDialog(context, 'WeaponDex'),
                      onSettings: () => _showSettings(context),
                    ),
                  ),
                  if (stageValue != null)
                    Positioned(
                      top: 12,
                      left: 72,
                      right: 72,
                      child: _BattleBanner(stage: stageValue),
                    ),
                  if (stageValue != null)
                    Positioned(
                      bottom: 12,
                      left: 16,
                      right: 16,
                      child: _BattleProgress(stage: stageValue),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 45,
              child: _BottomPanel(
                selectedTab: _selectedTab,
                onTabChanged: (index) => setState(() => _selectedTab = index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureDialog(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GameColors.panel,
        title: Text(title),
        content: const Text('This feature is coming soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showBattlePass(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const BattlePassScreen(),
    );
  }

  void _showDailyLoginRewards(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const DailyLoginRewardsScreen(),
    );
  }

  void _showOnlineRewards(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const OnlineRewardsScreen(),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const SettingsPopup(),
    );
  }
}

class _LeftSideMenu extends ConsumerWidget {
  final VoidCallback onLoginRewards;
  final VoidCallback onOnlineRewards;
  final VoidCallback onEvents;
  final VoidCallback onBattlePass;

  const _LeftSideMenu({
    required this.onLoginRewards,
    required this.onOnlineRewards,
    required this.onEvents,
    required this.onBattlePass,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battlePass = ref.watch(battlePassManagerProvider).valueOrNull;
    final dailyLoginRewards = ref.watch(dailyLoginRewardsManagerProvider).valueOrNull;
    final onlineRewards = ref.watch(onlineRewardsManagerProvider).valueOrNull;
    return Column(
      children: [
        const QuestButton(),
        const SizedBox(height: 10),
        FloatingMenuButton(
          icon: Icons.card_giftcard,
          color: Colors.pink,
          onTap: onLoginRewards,
          hasNotification: dailyLoginRewards?.hasClaimable ?? false,
        ),
        const SizedBox(height: 10),
        FloatingMenuButton(
          icon: Icons.hourglass_top,
          color: Colors.blue,
          onTap: onOnlineRewards,
          hasNotification: onlineRewards?.hasClaimable ?? false,
          badgeText: (onlineRewards?.storedRewards ?? 0) > 0
              ? '${onlineRewards?.storedRewards}'
              : '',
        ),
        const SizedBox(height: 10),
        FloatingMenuButton(
          icon: Icons.event,
          color: Colors.orange,
          onTap: onEvents,
        ),
        const SizedBox(height: 10),
        FloatingMenuButton(
          icon: Icons.local_fire_department,
          color: Colors.red,
          onTap: onBattlePass,
          hasNotification: battlePass?.hasClaimable ?? false,
        ),
      ],
    );
  }
}

class _RightSideMenu extends StatelessWidget {
  final VoidCallback onWeaponDex;
  final VoidCallback onSettings;

  const _RightSideMenu({
    required this.onWeaponDex,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FloatingMenuButton(
          icon: Icons.menu_book,
          color: Colors.blue,
          onTap: onWeaponDex,
        ),
        const SizedBox(height: 10),
        FloatingMenuButton(
          icon: Icons.settings,
          color: Colors.white,
          onTap: onSettings,
        ),
      ],
    );
  }
}

class _BattleBanner extends StatelessWidget {
  final Stage stage;

  const _BattleBanner({required this.stage});

  @override
  Widget build(BuildContext context) {
    final isBoss = stage.wave == stage.enemiesPerWave;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GameColors.panel.withValues(alpha:0.95),
            GameColors.panelLight.withValues(alpha:0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBoss ? Colors.red.withValues(alpha:0.6) : Colors.white.withValues(alpha:0.15),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Stage ${stage.index} - Wave ${stage.wave}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          if (isBoss)
            const Text(
              'BOSS WAVE',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red),
            ),
        ],
      ),
    );
  }
}

class _BattleProgress extends StatelessWidget {
  final Stage stage;

  const _BattleProgress({required this.stage});

  @override
  Widget build(BuildContext context) {
    final progress = stage.wave / stage.enemiesPerWave;
    final isBoss = stage.wave == stage.enemiesPerWave;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: GameColors.panel.withValues(alpha:0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wave Progress',
                style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha:0.7)),
              ),
              Text(
                '${stage.wave} / ${stage.enemiesPerWave}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha:0.1),
              color: isBoss ? Colors.red : Colors.amber,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  final int selectedTab;
  final void Function(int) onTabChanged;

  const _BottomPanel({
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GameColors.panel.withValues(alpha:0.95),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        children: [
          _TabBar(
            selectedTab: selectedTab,
            onTabChanged: onTabChanged,
          ),
          Expanded(
            child: IndexedStack(
              index: selectedTab,
              children: const [
                HeroesTab(),
                UpgradesTab(),
                BagTab(),
                ShopTab(),
                AchievementsTab(),
                RebirthTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final int selectedTab;
  final void Function(int) onTabChanged;

  const _TabBar({
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (Icons.person, 'Heroes'),
      (Icons.arrow_upward, 'Upgrades'),
      (Icons.backpack, 'Bag'),
      (Icons.store, 'Shop'),
      (Icons.emoji_events, 'Achievements'),
      (Icons.replay, 'Rebirth'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final (icon, label) = tabs[index];
          final selected = index == selectedTab;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: selected ? Colors.amber.withValues(alpha:0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: InkWell(
                onTap: () => onTabChanged(index),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 22,
                        color: selected ? Colors.amber : Colors.white70,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: selected ? Colors.amber : Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
