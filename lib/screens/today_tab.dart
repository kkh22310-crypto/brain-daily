import 'package:flutter/material.dart';

import '../data/store.dart';
import '../games/registry.dart';
import '../theme.dart';
import 'habits_tab.dart';
import 'widgets.dart';

class TodayTab extends StatelessWidget {
  const TodayTab({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 6) return '늦은 밤에도 반가워요 🌙';
    if (h < 12) return '좋은 아침이에요 ☀️';
    if (h < 18) return '좋은 오후예요 🌿';
    return '오늘 하루도 수고했어요 🌙';
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    final plan = store.todayPlan(allGames);
    final now = DateTime.now();
    final played = store.playedOn(now);
    final done = plan.where((g) => played.contains(g.id)).length;
    final allDone = done == plan.length;
    final tt = Theme.of(context).textTheme;
    final weekCount = store.sessions
        .where((s) => now.difference(s.date).inDays < 7)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PageHeader('오늘의 두뇌 훈련', subtitle: _greeting()),
        const SizedBox(height: 18),
        // 메인 카드
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: Brand.gradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                  color: Brand.primary.withValues(alpha: 0.35),
                  blurRadius: 30,
                  offset: const Offset(0, 14)),
            ],
          ),
          child: Column(children: [
            Row(children: [
              ProgressRing(
                value: plan.isEmpty ? 0 : done / plan.length,
                size: 100,
                center: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('$done/${plan.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900)),
                  const Text('완료',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        allDone
                            ? '오늘 훈련 완료! 🎉'
                            : (done == 0 ? '10분이면 충분해요' : '거의 다 왔어요!'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text('🔥 ${store.streak}일 연속',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Brand.primary),
                onPressed: () {
                  final next = plan.firstWhere((g) => !played.contains(g.id),
                      orElse: () => plan.first);
                  openGame(context, next, plan: plan);
                },
                child: Text(allDone
                    ? '한 번 더 하기'
                    : (done == 0 ? '훈련 시작하기' : '이어서 하기')),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: _MiniStat(
                  icon: Icons.calendar_month_rounded,
                  color: const Color(0xFF38BDF8),
                  value: '${store.activeDays}',
                  label: '총 훈련일')),
          const SizedBox(width: 10),
          Expanded(
              child: _MiniStat(
                  icon: Icons.bolt_rounded,
                  color: const Color(0xFFFFB020),
                  value: '$weekCount',
                  label: '이번 주 판')),
          const SizedBox(width: 10),
          Expanded(
              child: _MiniStat(
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFF22C55E),
                  value: '${store.habitsOn(now).length}/${habitList.length}',
                  label: '오늘 습관')),
        ]),
        SectionTitle('오늘의 코스',
            trailing: Text('매일 바뀌어요',
                style: tt.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant))),
        for (var i = 0; i < plan.length; i++)
          GameTile(
              game: plan[i],
              done: played.contains(plan[i].id),
              plan: plan,
              step: i + 1),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value, label;
  const _MiniStat(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 10),
        Text(value,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        Text(label,
            style: tt.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
    );
  }
}
