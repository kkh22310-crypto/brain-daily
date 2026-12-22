import 'package:flutter/material.dart';

import '../data/store.dart';
import '../games/registry.dart';
import '../models.dart';
import '../theme.dart';
import 'widgets.dart';

class GamesTab extends StatelessWidget {
  const GamesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const PageHeader('모든 게임', subtitle: '자유롭게 연습해요'),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth > 640 ? 3 : 2;
          return GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.78,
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
    final best = Store.I.best(game.id);
    final lv = Store.I.level(game.id);
    return SoftCard(
      padding: EdgeInsets.zero,
      onTap: () => openGame(context, game),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 92,
            decoration: BoxDecoration(gradient: game.domain.gradient),
            child: Stack(children: [
              Positioned(
                right: -14,
                bottom: -18,
                child: Icon(game.icon,
                    size: 96, color: Colors.white.withValues(alpha: 0.22)),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(game.icon, color: Colors.white, size: 30),
                    const Spacer(),
                    Text(game.domain.label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                  ],
                ),
              ),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(game.short,
                        style: tt.bodySmall?.copyWith(height: 1.4),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis),
                  ),
                  Row(children: [
                    _LevelDots(level: lv, color: game.domain.color),
                    const Spacer(),
                    Text(best > 0 ? '최고 $best' : 'NEW',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: best > 0
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Brand.pink)),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelDots extends StatelessWidget {
  final int level;
  final Color color;
  const _LevelDots({required this.level, required this.color});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Lv.$level ',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w900, color: color)),
          for (var i = 0; i < 5; i++)
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < (level / 2).ceil()
                    ? color
                    : color.withValues(alpha: 0.18),
              ),
            ),
        ],
      );
}
