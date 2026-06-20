import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/battle_pass/battle_pass_manager.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

const double _nodeWidth = 88;
const double _nodeHeight = 112;
const double _nodeSpacing = 12;

class BattlePassScreen extends ConsumerStatefulWidget {
  const BattlePassScreen({super.key});

  @override
  ConsumerState<BattlePassScreen> createState() => _BattlePassScreenState();
}

class _BattlePassScreenState extends ConsumerState<BattlePassScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final battlePass = ref.watch(battlePassManagerProvider).valueOrNull;
    if (battlePass == null) {
      return const Dialog(child: Center(child: CircularProgressIndicator()));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentLevel(battlePass);
    });

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.75,
        height: MediaQuery.of(context).size.height * 0.7,
        child: GameCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Header(battlePass: battlePass),
              const SizedBox(height: 16),
              Expanded(
                child: _RewardTrack(
                  battlePass: battlePass,
                  scrollController: _scrollController,
                ),
              ),
              const SizedBox(height: 12),
              _PremiumBanner(battlePass: battlePass),
            ],
          ),
        ),
      ),
    );
  }

  void _scrollToCurrentLevel(BattlePass battlePass) {
    if (!_scrollController.hasClients) return;
    final target = battlePass.currentLevel.clamp(1, 50);
    const itemWidth = _nodeWidth + _nodeSpacing;
    final offset = (target - 1) * itemWidth -
        _scrollController.position.viewportDimension / 2 +
        itemWidth / 2;
    _scrollController.animateTo(
      offset.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }
}

class _Header extends StatelessWidget {
  final BattlePass battlePass;

  const _Header({required this.battlePass});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red),
              ),
              child: const Icon(Icons.local_fire_department, color: Colors.red, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Battle Pass Lv ${battlePass.currentLevel}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    battlePass.currentLevel >= 50
                        ? 'Max Level Reached'
                        : '${battlePass.currentXp.compact()} / ${battlePass.xpRequiredForCurrentLevel.compact()} XP',
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: battlePass.progress,
            minHeight: 12,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            color: Colors.red,
          ),
        ),
      ],
    );
  }
}

class _RewardTrack extends StatelessWidget {
  final BattlePass battlePass;
  final ScrollController scrollController;

  const _RewardTrack({
    required this.battlePass,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _TrackLabels(),
        const SizedBox(width: 8),
        Expanded(
          child: SingleChildScrollView(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TrackRow(
                    battlePass: battlePass,
                    isPremium: false,
                  ),
                  const SizedBox(height: 12),
                  _TrackRow(
                    battlePass: battlePass,
                    isPremium: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackLabels extends StatelessWidget {
  const _TrackLabels();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _label('FREE', Colors.white),
        const SizedBox(height: 12),
        _label('PREMIUM', Colors.amber),
      ],
    );
  }

  Widget _label(String text, Color color) {
    return SizedBox(
      width: 24,
      height: _nodeHeight,
      child: Center(
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  final BattlePass battlePass;
  final bool isPremium;

  const _TrackRow({
    required this.battlePass,
    required this.isPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(50, (index) {
        final level = index + 1;
        return _RewardNode(
          level: level,
          battlePass: battlePass,
          isPremium: isPremium,
        );
      }),
    );
  }
}

class _RewardNode extends ConsumerWidget {
  final int level;
  final BattlePass battlePass;
  final bool isPremium;

  const _RewardNode({
    required this.level,
    required this.battlePass,
    required this.isPremium,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reward = isPremium
        ? BattlePassManager.premiumRewardForLevel(level)
        : BattlePassManager.freeRewardForLevel(level);
    final isFutureLevel = level > battlePass.currentLevel;
    final isPremiumLocked = isPremium && !battlePass.isPremium && !isFutureLevel;
    final isLocked = isFutureLevel || isPremiumLocked;
    final isClaimed = isPremium
        ? battlePass.isPremiumClaimed(level)
        : battlePass.isFreeClaimed(level);
    final canClaim = isPremium
        ? battlePass.canClaimPremium(level)
        : battlePass.canClaimFree(level);

    final color = _rewardColor(reward);
    final icon = _rewardIcon(reward.type);
    final quantity = reward.amount > 1 ? reward.amount.compact() : '';

    return Container(
      width: _nodeWidth,
      height: _nodeHeight,
      margin: const EdgeInsets.only(right: _nodeSpacing),
      child: Stack(
        children: [
          GameCard(
            padding: const EdgeInsets.all(8),
            accentColor: isPremium ? Colors.amber : color,
            glowing: canClaim,
            onTap: canClaim
                ? () => isPremium
                    ? ref.read(battlePassManagerProvider.notifier).claimPremium(level)
                    : ref.read(battlePassManagerProvider.notifier).claimFree(level)
                : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 34),
                const SizedBox(height: 4),
                if (quantity.isNotEmpty)
                  Text(
                    quantity,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isLocked
                        ? Colors.white.withValues(alpha: 0.1)
                        : color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isLocked ? Colors.white24 : color,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Lv. $level',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.white54 : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (canClaim)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(UiConstants.borderRadius),
                  ),
                ),
                child: const Text(
                  'CLAIM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          if (isClaimed)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(UiConstants.borderRadius),
                ),
                child: const Center(
                  child: Icon(Icons.check_circle, color: Colors.green, size: 36),
                ),
              ),
            ),
          if (!isClaimed && isLocked)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(UiConstants.borderRadius),
                ),
                child: Center(
                  child: Icon(
                    isPremiumLocked ? Icons.workspace_premium : Icons.lock,
                    color: isPremiumLocked ? Colors.amber : Colors.white54,
                    size: 28,
                  ),
                ),
              ),
            ),
          if (!isClaimed && isPremiumLocked)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(UiConstants.borderRadius),
                  ),
                ),
                child: const Text(
                  'Premium Required',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PremiumBanner extends ConsumerWidget {
  final BattlePass battlePass;

  const _PremiumBanner({required this.battlePass});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (battlePass.isPremium) {
      return GameCard(
        accentColor: Colors.amber,
        child: Row(
          children: [
            const Icon(Icons.workspace_premium, color: Colors.amber, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Premium Active',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.amber),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => ref.read(battlePassManagerProvider.notifier).claimAllPremium(),
              child: const Text('Claim All Premium'),
            ),
          ],
        ),
      );
    }
    return GameCard(
      accentColor: Colors.amber,
      child: Row(
        children: [
          const Icon(Icons.workspace_premium, color: Colors.amber, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Premium Locked',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.amber),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => ref.read(battlePassManagerProvider.notifier).setPremium(true),
            child: const Text('Unlock Premium'),
          ),
        ],
      ),
    );
  }
}

Color _rewardColor(BattlePassReward reward) {
  return switch (reward.type) {
    BattlePassRewardType.gold => Colors.amber,
    BattlePassRewardType.gems => Colors.cyan,
    BattlePassRewardType.souls => Colors.purple,
    BattlePassRewardType.equipmentChest => Colors.brown,
    BattlePassRewardType.weaponChest => Colors.deepOrange,
    BattlePassRewardType.epicChest => Colors.purple,
    BattlePassRewardType.radiantChest => Colors.red,
    BattlePassRewardType.equipment => reward.rarity?.color ?? Colors.white,
  };
}

IconData _rewardIcon(BattlePassRewardType type) {
  return switch (type) {
    BattlePassRewardType.gold => Icons.monetization_on,
    BattlePassRewardType.gems => Icons.diamond,
    BattlePassRewardType.souls => Icons.bubble_chart,
    BattlePassRewardType.equipmentChest => Icons.backpack,
    BattlePassRewardType.weaponChest => Icons.sports_martial_arts,
    BattlePassRewardType.epicChest => Icons.star,
    BattlePassRewardType.radiantChest => Icons.auto_awesome,
    BattlePassRewardType.equipment => Icons.shield,
  };
}
