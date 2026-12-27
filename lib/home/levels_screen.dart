import 'package:flutter/material.dart';

import '../game/levels.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key, required this.solved, required this.onPick});
  final int solved;
  final void Function(int index) onPick;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Levels')),
    body: GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 84, mainAxisSpacing: 10, crossAxisSpacing: 10),
      itemCount: levels.length,
      itemBuilder: (context, i) => Semantics(
        label: i < solved ? 'solved' : i > solved ? 'locked' : 'next',
        child: FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            backgroundColor: i < solved ? const Color(0xFF3B7340) : const Color(0xFF8C5628),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: i > solved
              ? null
              : () {
                  Navigator.pop(context);
                  onPick(i);
                },
          child: Text('${i + 1}', style: const TextStyle(fontSize: 20)),
        ),
      ),
    ),
  );
}
