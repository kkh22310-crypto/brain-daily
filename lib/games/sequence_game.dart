import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/sound.dart';
import '../models.dart';
import 'common.dart';

/// 불빛 순서 기억 (코르시 블록 과제). 길이가 성공하면 늘고 실패하면 준다.
class SequenceGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const SequenceGame({super.key, required this.level, required this.onFinish});

  @override
  State<SequenceGame> createState() => _SequenceGameState();
}

enum _Phase { watch, input, feedback }

class _SequenceGameState extends State<SequenceGame> {
  static const rounds = 6;
  final rnd = Random();
  late final int grid;
  late int len;
  int round = 0, successes = 0, score = 0, maxLen = 0;
  _Phase phase = _Phase.watch;
  List<int> seq = [];
  int? lit;
  int? tapped;
  bool? lastOk;
  int inputIdx = 0;
  bool alive = true;

  int get cells => grid * grid;
  int get onMs => max(350, 750 - widget.level * 35);

  @override
  void initState() {
    super.initState();
    grid = widget.level >= 6 ? 4 : 3;
    len = 2 + (widget.level + 1) ~/ 2;
    _startRound();
  }

  Future<void> _wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  Future<void> _startRound() async {
    seq = [];
    for (var i = 0; i < len; i++) {
      int c;
      do {
        c = rnd.nextInt(cells);
      } while (seq.isNotEmpty && seq.last == c);
      seq.add(c);
    }
    setState(() {
      phase = _Phase.watch;
      inputIdx = 0;
      lit = null;
      tapped = null;
    });
    await _wait(800);
    for (final c in seq) {
      if (!alive) return;
      Sound.I.play(Sfx.flip, volume: 0.6);
      setState(() => lit = c);
      await _wait(onMs);
      if (!alive) return;
      setState(() => lit = null);
      await _wait(250);
    }
    if (!alive) return;
    setState(() => phase = _Phase.input);
  }

  void _tap(int c) {
    if (phase != _Phase.input) return;
    Sound.I.play(Sfx.tap, volume: 0.5);
    setState(() => tapped = c);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (alive && tapped == c) setState(() => tapped = null);
    });
    if (c == seq[inputIdx]) {
      inputIdx++;
      if (inputIdx >= seq.length) _endRound(true);
    } else {
      _endRound(false);
    }
  }

  Future<void> _endRound(bool ok) async {
    Sound.I.feedback(ok);
    setState(() {
      phase = _Phase.feedback;
      lastOk = ok;
    });
    if (ok) {
      successes++;
      score += len * 10;
      maxLen = max(maxLen, len);
      len++;
    } else {
      len = max(2, len - 1);
    }
    await _wait(1000);
    if (!alive) return;
    round++;
    if (round >= rounds) {
      widget.onFinish(GameResult(
        score: score,
        accuracy: ratio(successes, rounds),
        detail: '성공 $successes/$rounds · 최대 길이 $maxLen',
      ));
    } else {
      _startRound();
    }
  }

  @override
  void dispose() {
    alive = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final msg = switch (phase) {
      _Phase.watch => '순서를 잘 보세요 ($len개)',
      _Phase.input => '같은 순서로 누르세요 (${inputIdx}/${seq.length})',
      _Phase.feedback => lastOk == true ? '정답! 👍' : '아쉬워요',
    };
    return Column(
      children: [
        GameHeader(
          progress: round / rounds,
          left: '라운드 ${min(round + 1, rounds)} / $rounds',
          right: '점수 $score',
        ),
        const SizedBox(height: 8),
        Text(msg, style: Theme.of(context).textTheme.titleLarge),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GridView.count(
                  crossAxisCount: grid,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  physics: const NeverScrollableScrollPhysics(),
                  children: List.generate(cells, (i) {
                    final on = lit == i || tapped == i;
                    return GestureDetector(
                      onTap: () => _tap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          color: on ? const Color(0xFFFFC53D) : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: on
                              ? [
                                  const BoxShadow(
                                      color: Colors.amber, blurRadius: 16)
                                ]
                              : null,
                        ),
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
