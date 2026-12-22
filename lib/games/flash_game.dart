import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/sound.dart';
import '../models.dart';
import 'common.dart';

/// 순간 포착: 잠깐 보인 화면에서 다른 글자 하나의 위치를 맞힌다. (처리속도)
class FlashGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const FlashGame({super.key, required this.level, required this.onFinish});

  @override
  State<FlashGame> createState() => _FlashGameState();
}

enum _P { ready, show, mask, feedback }

class _FlashGameState extends State<FlashGame> {
  static const trials = 12;
  static const pairs = [
    ('ㅁ', 'ㅂ'),
    ('ㅇ', 'ㅎ'),
    ('O', 'Q'),
    ('E', 'F'),
    ('6', '9'),
    ('ㅏ', 'ㅑ'),
    ('M', 'N'),
    ('ㄷ', 'ㄹ'),
  ];
  final rnd = Random();
  late final int g;
  late final int exposureMs;
  _P phase = _P.ready;
  (String, String) pair = pairs[0];
  int target = 0;
  int? picked;
  int trial = 0, correct = 0;
  Timer? timer;
  final sw = Stopwatch();
  int totalReactMs = 0;

  @override
  void initState() {
    super.initState();
    g = widget.level <= 3 ? 3 : (widget.level <= 7 ? 4 : 5);
    exposureMs = max(180, 1000 - widget.level * 80);
    _startTrial();
  }

  void _startTrial() {
    pair = pairs[rnd.nextInt(pairs.length)];
    target = rnd.nextInt(g * g);
    picked = null;
    phase = _P.ready;
    timer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => phase = _P.show);
      timer = Timer(Duration(milliseconds: exposureMs), () {
        if (!mounted) return;
        setState(() => phase = _P.mask);
        sw
          ..reset()
          ..start();
      });
    });
  }

  void _tap(int i) {
    if (phase != _P.mask) return;
    sw.stop();
    totalReactMs += sw.elapsedMilliseconds;
    Sound.I.feedback(i == target);
    setState(() {
      picked = i;
      if (i == target) correct++;
      phase = _P.feedback;
    });
    timer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      trial++;
      if (trial >= trials) {
        widget.onFinish(GameResult(
          score: correct * (10 + widget.level * 2),
          accuracy: ratio(correct, trials),
          detail:
              '맞힘 $correct/$trials · 노출 ${exposureMs}ms · 평균 반응 ${(totalReactMs / trials).round()}ms',
        ));
      } else {
        setState(_startTrial);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final msg = switch (phase) {
      _P.ready => '가운데를 보세요',
      _P.show => '',
      _P.mask => '「${pair.$2}」는 어디 있었나요?',
      _P.feedback => picked == target ? '정답!' : '아쉬워요',
    };
    return Column(
      children: [
        GameHeader(
            progress: trial / trials,
            left: '${min(trial + 1, trials)} / $trials',
            right: '맞힘 $correct'),
        const SizedBox(height: 8),
        SizedBox(
            height: 32,
            child: Text(msg, style: Theme.of(context).textTheme.titleLarge)),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: phase == _P.ready
                    ? const Center(
                        child: Text('+',
                            style: TextStyle(
                                fontSize: 64, fontWeight: FontWeight.w300)))
                    : GridView.count(
                        crossAxisCount: g,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        physics: const NeverScrollableScrollPhysics(),
                        children: List.generate(g * g, (i) {
                          Color bg = cs.surfaceContainerHighest;
                          String label = '';
                          if (phase == _P.show) {
                            label = i == target ? pair.$2 : pair.$1;
                          } else if (phase == _P.mask) {
                            label = '?';
                          } else if (phase == _P.feedback) {
                            if (i == target) {
                              bg = Colors.green.shade300;
                              label = pair.$2;
                            } else if (i == picked) {
                              bg = Colors.red.shade300;
                            }
                          }
                          return GestureDetector(
                            onTap: () => _tap(i),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(label,
                                  style: TextStyle(
                                      fontSize: g >= 5 ? 26 : 34,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface)),
                            ),
                          );
                        }),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
