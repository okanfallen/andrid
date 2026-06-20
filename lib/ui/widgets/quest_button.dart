import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/widgets/quest_panel.dart';

class QuestButton extends ConsumerWidget {
  const QuestButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyQuests = ref.watch(dailyQuestsManagerProvider).valueOrNull;
    final hasClaimable = dailyQuests?.hasClaimable ?? false;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openPanel(context),
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasClaimable ? Colors.amber.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.6),
            border: Border.all(
              color: hasClaimable ? Colors.amber : Colors.white70,
              width: 2,
            ),
            boxShadow: hasClaimable
                ? [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.6),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.assignment,
                color: Colors.white,
                size: 26,
              ),
              if (hasClaimable)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPanel(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const QuestPanel(),
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
  }
}
