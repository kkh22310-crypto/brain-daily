import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import 'common.dart';

/// N-back: N개 전에 나온 글자와 같으면 버튼을 누른다. (작업기억)
class NBackGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const NBackGame({super.key, required this.level, required this.onFinish});

  @override
  State<NBackGame> createState() => _NBackGameState();
}

class _NBackGameState extends State<NBackGame> with FlashFeedback {
  static const symbols = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅅ', 'ㅇ'];
  final rnd = Random();
  late final int n;
  late final int intervalMs;
  late final List<String> seq;
  int idx = -1;
  bool pressed = false;
  bool showing = false;
  int hits = 0, misses = 0, falseAlarms = 0, rejections = 0;
  Timer? timer;
  bool done = false;

  int get trials => 20 + n;

  @override
  void initState() {
    super.initState();
    n = (((widget.level - 1) ~/ 3) + 1).clamp(1, 4);
    intervalMs = 2600 - ((widget.level - 1) % 3) * 350;
    seq = [];
    for (var i = 0; i < 20 + n; i++) {
      if (i >= n && rnd.nextDouble() < 0.3) {
        seq.add(seq[i - n]);
      } else {
        String s;
        do {
          s = symbols[rnd.nextInt(symbols.length)];
        } while (i >= n && s == seq[i - n]);
        seq.add(s);
      }
    }
    timer = Timer(const Duration(milliseconds: 700), _next);
  }

  bool _isMatch(int i) => i >= n && seq[i] == seq[i - n];

  void _evaluate() {
    if (idx < n) return;
    final m = _isMatch(idx);
    if (m && pressed) {
      hits++;
    } else if (m) {
      misses++;
    } else if (pressed) {
      falseAlarms++;
    } else {
      rejections++;
    }
  }

  void _next() {
    if (!mounted) return;
    if (idx >= 0) _evaluate();
    idx++;
    if (idx >= trials) {
      _finish();
      return;
    }
    setState(() {
      pressed = false;
      showing = true;
    });
    timer = Timer(Duration(milliseconds: (intervalMs * 0.7).round()), () {
      if (!mounted) return;
      setState(() => showing = false);
      timer = Timer(Duration(milliseconds: (intervalMs * 0.3).round()), _next);
    });
  }

  void _press() {
    if (idx < n || pressed || done) return;
    setState(() => pressed = true);
    flash(_isMatch(idx));
  }

  void _finish() {
    if (done) return;
    done = true;
    final scored = trials - n;
    final acc = ratio(hits + rejections, scored);
    final score = max(0, (hits * 10 + rejections * 2 - falseAlarms * 5) * n);
    widget.onFinish(GameResult(
      score: score,
      accuracy: acc,
      detail: '$n-back · 맞힘 $hits · 놓침 $misses · 잘못 누름 $falseAlarms',
    ));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final current = idx >= 0 && idx < trials ? idx + 1 : 0;
    return Column(
      children: [
        GameHeader(
          progress: trials == 0 ? 0 : current / trials,
          left: '$n개 전과 같으면 누르기',
          right: '$current / $trials',
        ),
        Expanded(
          child: Center(
            child: flashFrame(
              Container(
                width: 200,
                height: 200,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  showing && idx >= 0 && idx < trials ? seq[idx] : '',
                  style: TextStyle(
                      fontSize: 96,
                      fontWeight: FontWeight.w800,
                      color: cs.onPrimaryContainer),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            idx < n ? '처음 $n개는 기억만 하세요' : '$n개 전에 나온 글자와 같나요?',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: BigChoice(
              label: pressed ? '눌렀어요' : '같아요!',
              height: 80,
              onTap: idx < n || pressed ? null : _press,
            ),
          ),
        ),
      ],
    );
  }
}
