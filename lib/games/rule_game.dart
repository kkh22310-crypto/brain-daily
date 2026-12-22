import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import 'common.dart';

/// 규칙 찾기: 수열의 규칙을 찾아 다음 수를 고른다. (추론)
class RuleGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const RuleGame({super.key, required this.level, required this.onFinish});

  @override
  State<RuleGame> createState() => _RuleGameState();
}

class _RuleGameState extends State<RuleGame> with TimedGame, FlashFeedback {
  static const ruleCountByLevel = [1, 2, 3, 4, 5, 6, 7, 8, 8, 8];
  final rnd = Random();
  List<int> terms = [];
  int answer = 0;
  List<int> choices = [];
  int correct = 0, wrong = 0;

  @override
  void initState() {
    super.initState();
    _next();
    startTimer(60000, _end);
  }

  (List<int>, int) _gen() {
    final r = rnd.nextInt(ruleCountByLevel[widget.level - 1]);
    final t = <int>[];
    switch (r) {
      case 0: // 같은 수 더하기
        final a = 2 + rnd.nextInt(8), s = 1 + rnd.nextInt(20);
        for (var i = 0; i < 6; i++) {
          t.add(s + i * a);
        }
      case 1: // 같은 수 빼기
        final a = 2 + rnd.nextInt(8), s = 60 + rnd.nextInt(40);
        for (var i = 0; i < 6; i++) {
          t.add(s - i * a);
        }
      case 2: // 곱하기
        final m = 2 + rnd.nextInt(2);
        var v = 1 + rnd.nextInt(4);
        for (var i = 0; i < 6; i++) {
          t.add(v);
          v *= m;
        }
      case 3: // 번갈아 더하기
        final a = 1 + rnd.nextInt(9);
        var b = 1 + rnd.nextInt(9);
        if (b == a) b = a + 3;
        var v = 1 + rnd.nextInt(10);
        for (var i = 0; i < 6; i++) {
          t.add(v);
          v += i.isEven ? a : b;
        }
      case 4: // 차이가 1씩 커짐
        var v = 1 + rnd.nextInt(10);
        var d = 1 + rnd.nextInt(3);
        for (var i = 0; i < 6; i++) {
          t.add(v);
          v += d;
          d++;
        }
      case 5: // 앞의 두 수의 합
        t.addAll([1 + rnd.nextInt(5), 1 + rnd.nextInt(5)]);
        while (t.length < 6) {
          t.add(t[t.length - 1] + t[t.length - 2]);
        }
      case 6: // 제곱수
        final k = 1 + rnd.nextInt(5);
        for (var i = 0; i < 6; i++) {
          t.add((i + k) * (i + k));
        }
      default: // ×2 + c
        var v = 1 + rnd.nextInt(4);
        final c = 1 + rnd.nextInt(3);
        for (var i = 0; i < 6; i++) {
          t.add(v);
          v = v * 2 + c;
        }
    }
    return (t.sublist(0, 5), t[5]);
  }

  void _next() {
    final (ts, ans) = _gen();
    terms = ts;
    answer = ans;
    final set = <int>{ans};
    while (set.length < 4) {
      final d = (1 + rnd.nextInt(max(3, (ans.abs() * 0.2).round()))) *
          (rnd.nextBool() ? 1 : -1);
      set.add(ans + d);
    }
    choices = set.toList()..shuffle(rnd);
  }

  void _answer(int i) {
    if (ended) return;
    final ok = choices[i] == answer;
    if (ok) {
      correct++;
    } else {
      wrong++;
    }
    flash(ok);
    setState(_next);
  }

  void _end() {
    widget.onFinish(GameResult(
      score: max(0, correct * 15 - wrong * 5),
      accuracy: ratio(correct, correct + wrong),
      detail: '정답 $correct · 오답 $wrong',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        GameHeader(
            progress: timeLeftRatio,
            left: timeLeftText,
            right: '점수 ${max(0, correct * 15 - wrong * 5)}'),
        const SizedBox(height: 12),
        Text('다음에 올 수는?', style: Theme.of(context).textTheme.titleLarge),
        Expanded(
          child: Center(
            child: flashFrame(
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final v in terms) _chip('$v', cs.surfaceContainerHighest),
                  _chip('?', cs.primaryContainer),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ChoiceGrid(
              labels: choices.map((e) => '$e').toList(), onTap: _answer),
        ),
      ],
    );
  }

  Widget _chip(String s, Color bg) => Container(
        constraints: const BoxConstraints(minWidth: 56),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Text(s,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      );
}
