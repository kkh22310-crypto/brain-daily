import 'package:flutter/material.dart';

import '../data/store.dart';
import '../models.dart';
import 'play_screen.dart';

void openGame(BuildContext context, GameInfo game,
    {List<GameInfo> plan = const []}) {
  Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayScreen(game: game, plan: plan)));
}

class GameTile extends StatelessWidget {
  final GameInfo game;
  final bool done;
  final List<GameInfo> plan;
  const GameTile(
      {super.key, required this.game, this.done = false, this.plan = const []});

  @override
  Widget build(BuildContext context) {
    final lv = Store.I.level(game.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: game.domain.color.withValues(alpha: 0.15),
          foregroundColor: game.domain.color,
          child: Icon(game.icon),
        ),
        title: Text(game.name,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${game.domain.label} · Lv.$lv'),
        trailing: done
            ? const Icon(Icons.check_circle, color: Colors.green, size: 30)
            : const Icon(Icons.play_circle_fill, size: 30),
        onTap: () => openGame(context, game, plan: plan),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
      );
}
