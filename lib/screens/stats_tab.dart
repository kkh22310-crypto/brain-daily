import 'dart:math';

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../games/registry.dart';
import '../models.dart';
import 'widgets.dart';

class StatsTab extends StatelessWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    // 최근 7일 훈련 횟수
    final now = DateTime.now();
    final days = List.generate(
        7, (i) => DateTime(now.year, now.month, now.day - (6 - i)));
    final counts = days
        .map((d) =>
            store.sessions.where((s) => dayKey(s.date) == dayKey(d)).length)
        .toList();
    final maxCount = max(1, counts.fold<int>(0, (a, b) => a > b ? a : b));
    const week = ['월', '화', '수', '목', '금', '토', '일'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('나의 기록',
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('총 ${store.sessions.length}판 · ${store.activeDays}일 훈련',
            style: tt.bodyMedium),
        const SectionTitle('최근 7일'),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(counts[i] == 0 ? '' : '${counts[i]}',
                              style: tt.bodySmall),
                          const SizedBox(height: 4),
                          Container(
                            height: 90 * counts[i] / maxCount + 2,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: i == 6 ? cs.primary : cs.primary.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(week[days[i].weekday - 1], style: tt.bodySmall),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('영역별 레벨'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final d in Domain.values) _DomainRow(domain: d),
              ],
            ),
          ),
        ),
        const SectionTitle('게임별 기록'),
        for (final g in allGames) _GameStat(game: g),
        const SizedBox(height: 8),
        Text(
          '레벨은 정답률 85% 이상이면 오르고 60% 미만이면 내려갑니다. '
          '게임 점수는 그 게임을 얼마나 잘하게 되었는지를 보여줄 뿐, 지능이나 건강 상태를 진단하지 않습니다.',
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _DomainRow extends StatelessWidget {
  final Domain domain;
  const _DomainRow({required this.domain});

  @override
  Widget build(BuildContext context) {
    final games = allGames.where((g) => g.domain == domain).toList();
    final played =
        games.where((g) => Store.I.history(g.id).isNotEmpty).toList();
    final avg = played.isEmpty
        ? 0.0
        : played.map((g) => Store.I.level(g.id)).reduce((a, b) => a + b) /
            played.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        SizedBox(
            width: 72,
            child: Text(domain.label,
                style: const TextStyle(fontWeight: FontWeight.w700))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: avg / Store.maxLevel,
              minHeight: 12,
              color: domain.color,
              backgroundColor: domain.color.withValues(alpha: 0.12),
            ),
          ),
        ),
        SizedBox(
            width: 56,
            child: Text(played.isEmpty ? '-' : 'Lv.${avg.toStringAsFixed(1)}',
                textAlign: TextAlign.right)),
      ]),
    );
  }
}

class _GameStat extends StatelessWidget {
  final GameInfo game;
  const _GameStat({required this.game});

  @override
  Widget build(BuildContext context) {
    final h = Store.I.history(game.id);
    final tt = Theme.of(context).textTheme;
    final recent = h.length > 12 ? h.sublist(h.length - 12) : h;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(game.icon, color: game.domain.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(game.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                    h.isEmpty
                        ? '아직 기록이 없어요'
                        : 'Lv.${Store.I.level(game.id)} · 최고 ${Store.I.best(game.id)}점 · ${h.length}판',
                    style: tt.bodySmall),
              ],
            ),
          ),
          SizedBox(
            width: 100,
            height: 36,
            child: CustomPaint(
              painter: _Sparkline(
                  recent.map((e) => e.score).toList(), game.domain.color),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Sparkline extends CustomPainter {
  final List<int> values;
  final Color color;
  _Sparkline(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final hi = values.reduce((a, b) => a > b ? a : b).toDouble();
    final lo = values.reduce((a, b) => a < b ? a : b).toDouble();
    final span = max(1.0, hi - lo);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - (values[i] - lo) / span * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _Sparkline old) =>
      old.values != values || old.color != color;
}
