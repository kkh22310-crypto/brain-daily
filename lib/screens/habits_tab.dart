import 'package:flutter/material.dart';

import '../data/store.dart';
import 'widgets.dart';

class Habit {
  final String id, emoji, name, why;
  const Habit(this.id, this.emoji, this.name, this.why);
}

const habitList = [
  Habit('walk', '🚶', '30분 걷기', '유산소 운동은 기억을 담당하는 해마 건강과 관련이 깊어요.'),
  Habit('sleep', '😴', '7시간 이상 자기', '깊은 잠을 자는 동안 낮에 배운 것이 오래가는 기억으로 바뀌어요.'),
  Habit('read', '📖', '책 10쪽 읽기', '꾸준한 독서는 어휘력과 읽기 속도를 함께 키워요.'),
  Habit('talk', '💬', '누군가와 대화하기', '사람과의 교류는 나이 들어서도 인지 건강을 지키는 요인으로 꼽혀요.'),
  Habit('learn', '🎯', '새로운 것 배우기', '악기·외국어처럼 낯선 기술을 익히는 것도 좋은 두뇌 자극이에요.'),
];

class HabitsTab extends StatelessWidget {
  const HabitsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    final today = store.habitsOn(DateTime.now());
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final days = List.generate(
        7, (i) => DateTime(now.year, now.month, now.day - (6 - i)));
    const week = ['월', '화', '수', '목', '금', '토', '일'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('두뇌 건강 습관',
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('게임만큼, 아니 게임보다 더 중요한 생활 습관이에요.', style: tt.bodyMedium),
        const SectionTitle('오늘 한 것 체크'),
        for (final h in habitList)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: CheckboxListTile(
              value: today.contains(h.id),
              onChanged: (_) => store.toggleHabit(h.id),
              title: Text('${h.emoji}  ${h.name}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(h.why),
              controlAffinity: ListTileControlAffinity.trailing,
            ),
          ),
        const SectionTitle('최근 7일'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: Column(children: [
                      Text(week[d.weekday - 1], style: tt.bodySmall),
                      const SizedBox(height: 6),
                      _dot(context, store.habitsOn(d).length,
                          store.playedOn(d).isNotEmpty),
                    ]),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text('숫자: 그날 지킨 습관 수 · 테두리: 두뇌 게임을 한 날',
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ),
        const SectionTitle('이 앱에 대해'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '매일두뇌는 재미있게 두뇌를 쓰는 습관을 돕는 앱입니다. '
              '의료기기가 아니며, 질병을 예방하거나 치료하지 않습니다.\n\n'
              '연구에 따르면 두뇌 게임은 훈련한 과제의 실력을 확실히 높이지만, '
              '일상의 기억력이나 지능으로 얼마나 옮겨가는지는 아직 논쟁 중입니다. '
              '그래서 운동·수면·독서·대화 같은 생활 습관을 함께 챙기도록 만들었습니다.',
              style: tt.bodyMedium?.copyWith(height: 1.6),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('모든 기록 지우기'),
                content: const Text('게임 기록, 레벨, 습관 기록이 모두 지워집니다. 되돌릴 수 없어요.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('취소')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('지우기')),
                ],
              ),
            );
            if (ok == true) await store.resetAll();
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('모든 기록 지우기'),
        ),
      ],
    );
  }

  Widget _dot(BuildContext context, int n, bool played) {
    final cs = Theme.of(context).colorScheme;
    final a = (n / habitList.length).clamp(0.0, 1.0);
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: n == 0
            ? cs.surfaceContainerHighest
            : Colors.green.withValues(alpha: 0.25 + 0.75 * a),
        border: played ? Border.all(color: cs.primary, width: 2.5) : null,
      ),
      child: Text(n == 0 ? '' : '$n',
          style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
