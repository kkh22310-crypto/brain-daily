import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import 'common.dart';

/// 스트룹: 글자의 뜻이 아니라 글자 색깔을 고른다. (집중·억제)
class StroopGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const StroopGame({super.key, required this.level, required this.onFinish});

  @override
  State<StroopGame> createState() => _StroopGameState();
}

class _StroopGameState extends State<StroopGame>
    with TimedGame, FlashFeedback {
  static const names = ['빨강', '파랑', '초록', '노랑'];
  static const colors = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFF9A825),
  ];
  final rnd = Random();
  int word = 0, ink = 0, correct = 0, wrong = 0;
  bool askMeaning = false;

  @override
  void initState() {
    super.initState();
    _nextTrial();
    startTimer(45000, _end);
  }

  void _nextTrial() {
    final congruentP = max(0.1, 0.35 - widget.level * 0.025);
    word = rnd.nextInt(4);
    ink = rnd.nextDouble() < congruentP ? word : (word + 1 + rnd.nextInt(3)) % 4;
    askMeaning = widget.level >= 6 && rnd.nextDouble() < 0.3;
  }

  void _answer(int i) {
    if (ended) return;
    final ok = i == (askMeaning ? word : ink);
    if (ok) {
      correct++;
    } else {
      wrong++;
    }
    flash(ok);
    setState(_nextTrial);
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
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        GameHeader(
            progress: timeLeftRatio,
            left: timeLeftText,
            right: '점수 ${max(0, correct * 10 - wrong * 5)}'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: askMeaning ? cs.tertiaryContainer : cs.secondaryContainer,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            askMeaning ? '글자의 「뜻」을 고르세요' : '글자의 「색깔」을 고르세요',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Center(
            child: flashFrame(
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(names[word],
                    style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        color: colors[ink])),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ChoiceGrid(labels: names, onTap: _answer),
        ),
      ],
    );
  }
}
