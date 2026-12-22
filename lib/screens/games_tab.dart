import 'package:flutter/material.dart';

import '../data/store.dart';
import '../games/registry.dart';
import '../models.dart';
import 'widgets.dart';

class GamesTab extends StatelessWidget {
  const GamesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('모든 게임',
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('원하는 게임을 골라 자유롭게 연습하세요.', style: tt.bodyMedium),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth > 600 ? 3 : 2;
          return GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.82,
            children: [for (final g in allGames) _GameCard(game: g)],
          );
        }),
      ],
    );
  }
}

class _GameCard extends StatelessWidget {
  final GameInfo game;
  const _GameCard({required this.game});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final c = game.domain.color;
    final best = Store.I.best(game.id);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openGame(context, game),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: c.withValues(alpha: 0.15),
                foregroundColor: c,
                child: Icon(game.icon, size: 26),
              ),
              const SizedBox(height: 10),
              Text(game.name,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Expanded(
                child: Text(game.short,
                    style: tt.bodySmall,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis),
              ),
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(game.domain.label,
                      style: TextStyle(
                          color: c, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                Text('Lv.${Store.I.level(game.id)}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              if (best > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('최고 $best점', style: tt.bodySmall),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
