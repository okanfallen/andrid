import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/features/providers/global_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = ref.watch(heroManagerProvider);
    final currency = ref.watch(currencyManagerProvider);
    final stage = ref.watch(stageManagerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Idle RPG'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Heroes: ${(hero.valueOrNull ?? []).length}'),
            Text('Gold: ${currency.valueOrNull?.gold ?? 0}'),
            Text('Stage: ${stage.valueOrNull?.index ?? 1}'),
          ],
        ),
      ),
    );
  }
}
