import 'package:flutter/material.dart';

import '../data/store.dart';
import '../games/registry.dart';
import 'habits_tab.dart';
import 'widgets.dart';

class TodayTab extends StatelessWidget {
  const TodayTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    final plan = store.todayPlan(allGames);
    final played = store.playedOn(DateTime.now());
    final done = plan.where((g) => played.contains(g.id)).length;
    final allDone = done == plan.length;
    final now = DateTime.now();
    const week = ['월', '화', '수', '목', '금', '토', '일'];
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final habitsDone = store.habitsOn(now).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${now.month}월 ${now.day}일 ${week[now.weekday - 1]}요일',
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
        Text('오늘의 두뇌 훈련',
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: _StatCard(
                  emoji: '🔥', value: '${store.streak}일', label: '연속 훈련')),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  emoji: '📅', value: '${store.activeDays}일', label: '총 훈련일')),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  emoji: '💚',
                  value: '$habitsDone/${habitList.length}',
                  label: '오늘 습관')),
        ]),
        const SizedBox(height: 16),
        Card(
          color: cs.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(allDone ? '오늘 훈련 완료! 🎉' : '약 10분이면 끝나요',
                    style: tt.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.onPrimaryContainer)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                      value: plan.isEmpty ? 0 : done / plan.length,
                      minHeight: 10),
                ),
                const SizedBox(height: 8),
                Text('$done / ${plan.length} 완료',
                    style: TextStyle(color: cs.onPrimaryContainer)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () {
                      final next = plan.firstWhere(
                          (g) => !played.contains(g.id),
                          orElse: () => plan.first);
                      openGame(context, next, plan: plan);
                    },
                    child: Text(allDone ? '한 번 더 하기' : (done == 0 ? '훈련 시작' : '이어서 하기'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('오늘의 훈련 코스'),
        for (final g in plan)
          GameTile(game: g, done: played.contains(g.id), plan: plan),
        const SizedBox(height: 8),
        Text('매일 다른 영역 4가지가 골고루 섞여 나옵니다.',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji, value, label;
  const _StatCard(
      {required this.emoji, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(value,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, style: tt.bodySmall),
        ]),
      ),
    );
  }
}
