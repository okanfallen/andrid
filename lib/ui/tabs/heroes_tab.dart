import 'package:flutter/material.dart' hide Hero;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/core/utils/hero_progression.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';
import 'package:idle_rpg/ui/tabs/hero_equipment_popup.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class HeroesTab extends ConsumerStatefulWidget {
  const HeroesTab({super.key});

  @override
  ConsumerState<HeroesTab> createState() => _HeroesTabState();
}

class _HeroesTabState extends ConsumerState<HeroesTab> {
  int _multiplier = 1;

  @override
  Widget build(BuildContext context) {
    final heroes = ref.watch(heroManagerProvider).valueOrNull ?? [];
    final currency = ref.watch(currencyManagerProvider).valueOrNull;
    final gold = currency?.gold ?? 0;
    const maxSlots = 10;
    final lockedCount = (maxSlots - heroes.length).clamp(0, maxSlots);

    return Column(
      children: [
        _HeroesHeader(
          selectedMultiplier: _multiplier,
          onMultiplierChanged: (value) => setState(() => _multiplier = value),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: heroes.length + lockedCount,
            itemBuilder: (context, index) {
              if (index < heroes.length) {
                return _HeroCard(
                  hero: heroes[index],
                  multiplier: _multiplier,
                  gold: gold,
                );
              }
              return _LockedHeroCard(
                slotIndex: index,
                gold: gold,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeroesHeader extends StatelessWidget {
  final int selectedMultiplier;
  final void Function(int) onMultiplierChanged;

  const _HeroesHeader({
    required this.selectedMultiplier,
    required this.onMultiplierChanged,
  });

  @override
  Widget build(BuildContext context) {
    const values = [1, 5, 25, 100];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: GameColors.panel,
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          Text('Heroes', style: GameStyles.title(context)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: GameColors.panelLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: values.map((value) {
                final selected = value == selectedMultiplier;
                return InkWell(
                  onTap: () => onMultiplierChanged(value),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: UiConstants.animationFast,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? Colors.amber.withValues(alpha: 0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'x$value',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.amber : Colors.white70,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends ConsumerWidget {
  final Hero hero;
  final int multiplier;
  final int gold;

  const _HeroCard({
    required this.hero,
    required this.multiplier,
    required this.gold,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cost = HeroProgression.upgradeCost(hero.level, multiplier);
    final canAfford = gold >= cost;
    final power = hero.effectiveDamage + hero.effectiveMaxHealth;
    final dps = (hero.effectiveDamage / hero.effectiveAttackSpeed.clamp(0.2, 2)).round();

    final heroes = ref.watch(heroManagerProvider).valueOrNull ?? [];
    final activeCount = heroes.where((h) => h.isActive).length;
    final canDeploy = !hero.isActive && activeCount < 3;
    final canRemove = hero.isActive && activeCount > 1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GameCard(
        accentColor: hero.isActive ? Colors.amber : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _HeroPortrait(active: hero.isActive),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hero.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lv ${hero.level}',
                        style: GameStyles.subtitle,
                      ),
                    ],
                  ),
                ),
                GameBadge(
                  text: hero.isActive ? 'ACTIVE' : 'RESERVE',
                  color: hero.isActive ? Colors.green : Colors.grey,
                  small: true,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _StatChip(icon: Icons.flash_on, label: 'PWR', value: power.compact()),
                const SizedBox(width: 8),
                _StatChip(icon: Icons.whatshot, label: 'DPS', value: dps.compact()),
                const SizedBox(width: 8),
                _StatChip(icon: Icons.favorite, label: 'HP', value: hero.effectiveMaxHealth.compact()),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canAfford ? Colors.amber : Colors.grey.shade700,
                      foregroundColor: canAfford ? Colors.black : Colors.white54,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    onPressed: canAfford
                        ? () async {
                            final spent = await ref
                                .read(currencyManagerProvider.notifier)
                                .spendGold(cost);
                            if (spent) {
                              await ref.read(heroManagerProvider.notifier).upgradeHero(hero, multiplier);
                              await ref.read(saveManagerProvider.notifier).saveGame();
                            }
                          }
                        : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Upgrade',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${cost.compact()} Gold',
                          style: TextStyle(fontSize: 10, color: canAfford ? Colors.black54 : Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _IconButton(
                  icon: Icons.backpack,
                  color: Colors.blue,
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => HeroEquipmentPopup(hero: hero),
                  ),
                ),
                const SizedBox(width: 6),
                _IconButton(
                  icon: hero.isActive ? Icons.remove : Icons.add,
                  color: hero.isActive ? Colors.red : Colors.green,
                  onPressed: hero.isActive
                      ? (canRemove ? () => ref.read(heroManagerProvider.notifier).setActive(hero, false) : null)
                      : (canDeploy ? () => ref.read(heroManagerProvider.notifier).setActive(hero, true) : null),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedHeroCard extends ConsumerWidget {
  final int slotIndex;
  final int gold;

  const _LockedHeroCard({
    required this.slotIndex,
    required this.gold,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cost = HeroProgression.costForIndex(slotIndex);
    final canPurchase = cost > 0 && gold >= cost;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GameCard(
        accentColor: Colors.grey,
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GameColors.panelLight,
                border: Border.all(color: Colors.grey.withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.lock, color: Colors.grey, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hero ${slotIndex + 1}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Locked',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canPurchase ? Colors.amber : Colors.grey.shade700,
                foregroundColor: canPurchase ? Colors.black : Colors.white54,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onPressed: canPurchase
                  ? () async {
                      final spent = await ref.read(currencyManagerProvider.notifier).spendGold(cost);
                      if (spent) {
                        await ref.read(heroManagerProvider.notifier).purchaseHero();
                        await ref.read(saveManagerProvider.notifier).saveGame();
                      }
                    }
                  : null,
              child: Text(
                cost > 0 ? '${cost.compact()} Gold' : 'Locked',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPortrait extends StatelessWidget {
  final bool active;

  const _HeroPortrait({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue, Colors.deepPurple],
        ),
        border: Border.all(
          color: active ? Colors.amber.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.2),
          width: 2,
        ),
        boxShadow: active
            ? [
                BoxShadow(color: Colors.amber.withValues(alpha: 0.3), blurRadius: 10, spreadRadius: 1),
              ]
            : null,
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 32),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: GameColors.panelLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.amber),
          const SizedBox(width: 4),
          Text(
            '$label $value',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _IconButton({
    required this.icon,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: GameColors.panelLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Icon(icon, color: onPressed != null ? color : Colors.grey, size: 20),
        ),
      ),
    );
  }
}
