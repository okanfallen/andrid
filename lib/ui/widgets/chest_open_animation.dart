import 'package:flutter/material.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/shop/shop_manager.dart';

class ChestOpenAnimation extends StatefulWidget {
  final ShopResult result;
  final VoidCallback onComplete;

  const ChestOpenAnimation({
    super.key,
    required this.result,
    required this.onComplete,
  });

  @override
  State<ChestOpenAnimation> createState() => _ChestOpenAnimationState();
}

class _ChestOpenAnimationState extends State<ChestOpenAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _revealed = true);
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _revealed ? _buildReward() : _buildChest(),
      ),
    );
  }

  Widget _buildChest() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + _controller.value * 0.2,
          child: Transform.rotate(
            angle: _controller.value * 0.2,
            child: child,
          ),
        );
      },
      child: const Icon(
        Icons.card_giftcard,
        size: 120,
        color: Colors.amber,
      ),
    );
  }

  Widget _buildReward() {
    final result = widget.result;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.star,
          size: 80,
          color: Colors.amber,
        ),
        const SizedBox(height: 16),
        if (result.hero != null)
          Text(
            'New Hero: ${result.hero!.name}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          )
        else if (result.equipment != null)
          Column(
            children: [
              Text(
                result.equipment!.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: result.equipment!.rarity.color,
                ),
              ),
              Text(
                '${result.equipment!.type.displayName} | ${result.equipment!.rarity.displayName}',
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                'HP +${result.equipment!.healthBonus} | DMG +${result.equipment!.damageBonus} | SPD +${result.equipment!.attackSpeedBonus.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          )
        else
          const Text(
            'No reward this time.',
            style: TextStyle(fontSize: 18),
          ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: widget.onComplete,
          child: const Text('Awesome'),
        ),
      ],
    );
  }
}
