import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class SettingsPopup extends ConsumerWidget {
  const SettingsPopup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsManagerProvider).valueOrNull;
    final playerStats = ref.watch(playerStatsManagerProvider).valueOrNull;
    final saveManager = ref.watch(saveManagerProvider);

    if (settings == null) {
      return const Dialog(child: Center(child: CircularProgressIndicator()));
    }

    final autoSaveActive = saveManager.valueOrNull != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: GameCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.settings, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Settings',
                    style: GameStyles.title(context),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ToggleTile(
                      icon: Icons.music_note,
                      label: 'Music',
                      value: settings.musicEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setMusic(value),
                    ),
                    _ToggleTile(
                      icon: Icons.volume_up,
                      label: 'Sound Effects',
                      value: settings.soundEffectsEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setSoundEffects(value),
                    ),
                    _ToggleTile(
                      icon: Icons.tag,
                      label: 'Damage Numbers',
                      value: settings.damageNumbersEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setDamageNumbers(value),
                    ),
                    _ToggleTile(
                      icon: Icons.card_giftcard,
                      label: 'Loot Popups',
                      value: settings.lootPopupsEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setLootPopups(value),
                    ),
                    _ToggleTile(
                      icon: Icons.vibration,
                      label: 'Screen Shake',
                      value: settings.screenShakeEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setScreenShake(value),
                    ),
                    _ToggleTile(
                      icon: Icons.speed,
                      label: 'Low Performance Mode',
                      value: settings.lowPerformanceModeEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setLowPerformanceMode(value),
                    ),
                    _ToggleTile(
                      icon: Icons.favorite,
                      label: 'Show HP Bars',
                      value: settings.showHpBarsEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setShowHpBars(value),
                    ),
                    _ToggleTile(
                      icon: Icons.replay,
                      label: 'Confirm Rebirth',
                      value: settings.confirmRebirthEnabled,
                      onChanged: (value) => ref.read(settingsManagerProvider.notifier).setConfirmRebirth(value),
                    ),
                    _InfoTile(
                      icon: Icons.save,
                      label: 'Auto Save',
                      value: autoSaveActive ? 'ON' : 'OFF',
                    ),
                    const Divider(color: Colors.white24),
                    _StatsSection(playerStats: playerStats),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GameCard(
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.amber,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GameCard(
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.amber),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final PlayerStats? playerStats;

  const _StatsSection({this.playerStats});

  @override
  Widget build(BuildContext context) {
    return GameCard(
      accentColor: Colors.purple,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Game Stats',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 10),
          _StatLine(label: 'Game Version', value: AppConstants.appVersion),
          _StatLine(
            label: 'Total Play Time',
            value: _formatDuration(playerStats?.totalPlayTime ?? Duration.zero),
          ),
          _StatLine(label: 'Total Rebirths', value: '${playerStats?.rebirths ?? 0}'),
          _StatLine(
            label: 'Highest Stage',
            value: '${playerStats?.highestStage ?? 1}-${playerStats?.highestWave ?? 1}',
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    if (days > 0) return '${days}d ${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;

  const _StatLine({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
