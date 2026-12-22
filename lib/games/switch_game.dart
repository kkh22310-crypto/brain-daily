import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import 'common.dart';

/// 규칙 전환: 위에 표시된 규칙(색깔/모양)에 따라 왼쪽·오른쪽을 고른다.
class SwitchGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const SwitchGame({super.key, required this.level, required this.onFinish});

  @override
  State<SwitchGame> createState() => _SwitchGameState();
}

class _SwitchGameState extends State<SwitchGame> with TimedGame, FlashFeedback {
  static const red = Color(0xFFE53935);
  static const blue = Color(0xFF1E88E5);
  final rnd = Random();
  bool ruleColor = true; // true: 색깔 규칙, false: 모양 규칙
  bool isRed = true;
  bool isCircle = true;
  int correct = 0, wrong = 0, switches = 0;

  @override
  void initState() {
    super.initState();
    _nextTrial(first: true);
    startTimer(45000, _end);
  }

  void _nextTrial({bool first = false}) {
    final p = 0.25 + widget.level * 0.03;
    if (!first && rnd.nextDouble() < p) {
      ruleColor = !ruleColor;
      switches++;
    }
    isRed = rnd.nextBool();
    isCircle = rnd.nextBool();
  }

  void _answer(bool left) {
    if (ended) return;
    final correctLeft = ruleColor ? isRed : isCircle;
    final ok = left == correctLeft;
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
      detail: '정답 $correct · 오답 $wrong · 규칙 바뀜 $switches번',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ruleBg = ruleColor ? const Color(0xFFFFE0B2) : const Color(0xFFC8E6C9);
    return Column(
      children: [
        GameHeader(
            progress: timeLeftRatio,
            left: timeLeftText,
            right: '점수 ${max(0, correct * 10 - wrong * 5)}'),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          width: double.infinity,
          decoration: BoxDecoration(
              color: ruleBg, borderRadius: BorderRadius.circular(16)),
          child: Text(
            ruleColor ? '규칙: 색깔로 고르기' : '규칙: 모양으로 고르기',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.black87),
          ),
        ),
        Expanded(
          child: Center(
            child: flashFrame(
              Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: isRed ? red : blue,
                    shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: isCircle ? null : BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
                child: BigChoice(
                    label: ruleColor ? '빨강' : '동그라미',
                    height: 80,
                    onTap: () => _answer(true))),
            const SizedBox(width: 12),
            Expanded(
                child: BigChoice(
                    label: ruleColor ? '파랑' : '네모',
                    height: 80,
                    onTap: () => _answer(false))),
          ]),
        ),
      ],
    );
  }
}
