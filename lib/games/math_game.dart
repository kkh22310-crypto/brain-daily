import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import 'common.dart';

/// 빠른 계산 (계산력·처리속도)
class MathGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const MathGame({super.key, required this.level, required this.onFinish});

  @override
  State<MathGame> createState() => _MathGameState();
}

class _MathGameState extends State<MathGame> with TimedGame, FlashFeedback {
  final rnd = Random();
  String question = '';
  int answer = 0;
  List<int> choices = [];
  int correct = 0, wrong = 0;

  @override
  void initState() {
    super.initState();
    _next();
    startTimer(45000, _end);
  }

  int _r(int lo, int hi) => lo + rnd.nextInt(hi - lo + 1);

  (String, int) _gen() {
    final l = widget.level;
    if (l <= 2) {
      final a = _r(1, 9), b = _r(1, 9);
      return ('$a + $b', a + b);
    }
    if (l <= 4) {
      if (rnd.nextBool()) {
        final a = _r(10, 49), b = _r(2, 20);
        return ('$a + $b', a + b);
      }
      final a = _r(20, 60), b = _r(2, 19);
      return ('$a − $b', a - b);
    }
    if (l <= 6) {
      switch (rnd.nextInt(3)) {
        case 0:
          final a = _r(15, 89), b = _r(11, 49);
          return ('$a + $b', a + b);
        case 1:
          final a = _r(40, 99), b = _r(11, 39);
          return ('$a − $b', a - b);
        default:
          final a = _r(2, 9), b = _r(2, 9);
          return ('$a × $b', a * b);
      }
    }
    if (l <= 8) {
      switch (rnd.nextInt(3)) {
        case 0:
          final a = _r(11, 19), b = _r(2, 9);
          return ('$a × $b', a * b);
        case 1:
          final b = _r(2, 9), q = _r(2, 12);
          return ('${b * q} ÷ $b', q);
        default:
          final a = _r(101, 499), b = _r(21, 99);
          return ('$a − $b', a - b);
      }
    }
    final a = _r(2, 30), b = _r(2, 9), c = _r(2, 9);
    if (rnd.nextBool()) return ('$a + $b × $c', a + b * c);
    return ('$b × $c − $a', b * c - a);
  }

  void _next() {
    final (q, ans) = _gen();
    question = q;
    answer = ans;
    final set = <int>{ans};
    while (set.length < 4) {
      final d = _r(1, max(3, (ans.abs() * 0.15).round())) *
          (rnd.nextBool() ? 1 : -1);
      set.add(ans + (rnd.nextInt(4) == 0 ? d * 10 : d));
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
      score: max(0, correct * 10 - wrong * 5),
      accuracy: ratio(correct, correct + wrong),
      detail: '정답 $correct · 오답 $wrong',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GameHeader(
            progress: timeLeftRatio,
            left: timeLeftText,
            right: '점수 ${max(0, correct * 10 - wrong * 5)}'),
        Expanded(
          child: Center(
            child: flashFrame(
              Padding(
                padding: const EdgeInsets.all(16),
                child: FittedBox(
                  child: Text('$question = ?',
                      style: const TextStyle(
                          fontSize: 52, fontWeight: FontWeight.w800)),
                ),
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
}
