import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/screens/hero_detail_screen.dart';

class HeroesScreen extends ConsumerWidget {
  const HeroesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroes = ref.watch(heroManagerProvider);
    final currency = ref.watch(currencyManagerProvider);

    final heroesValue = heroes.valueOrNull ?? [];
    final gold = currency.valueOrNull?.gold ?? 0;
    final canPurchase = heroesValue.length < 3 && gold >= 100;

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        title: const Text('Heroes'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: heroesValue.length,
                itemBuilder: (context, index) {
                  final hero = heroesValue[index];
                  return InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => HeroDetailScreen(hero: hero),
                      ),
                    ),
                    child: Card(
                      color: Colors.black.withValues(alpha: 0.3),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.blue,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hero.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'HP: ${hero.maxHealth} | DMG: ${hero.damage} | SPD: ${hero.attackSpeed}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canPurchase ? Colors.amber : Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: canPurchase
                      ? () {
                          ref.read(currencyManagerProvider.notifier).spendGold(100);
                          ref.read(heroManagerProvider.notifier).purchaseHero();
                        }
                      : null,
                  child: Text(
                    heroesValue.length >= 3
                        ? 'Max Heroes Reached'
                        : 'Purchase Hero (100 Gold)',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
