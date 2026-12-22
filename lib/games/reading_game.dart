import 'dart:math';

import 'package:flutter/material.dart';

import '../data/passages.dart';
import '../data/sound.dart';
import '../models.dart';
import 'common.dart';

/// 빠르게 읽고 이해하기: 읽는 속도와 이해도를 함께 잰다.
class ReadingGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const ReadingGame({super.key, required this.level, required this.onFinish});

  @override
  State<ReadingGame> createState() => _ReadingGameState();
}

class _ShuffledQ {
  final String q;
  final List<String> options;
  final int answer;
  _ShuffledQ(this.q, this.options, this.answer);
}

class _ReadingGameState extends State<ReadingGame> {
  final rnd = Random();
  late final List<Passage> picked;
  int pIdx = 0;
  bool reading = true;
  int qIdx = 0;
  List<_ShuffledQ> qs = [];
  final sw = Stopwatch();
  int totalChars = 0;
  int totalMs = 0;
  int correct = 0, totalQ = 0;
  int? chosen;

  @override
  void initState() {
    super.initState();
    final maxDiff = widget.level <= 3 ? 1 : (widget.level <= 6 ? 2 : 3);
    final minDiff = widget.level >= 8 ? 2 : 1;
    final pool = passages
        .where((p) => p.difficulty <= maxDiff && p.difficulty >= minDiff)
        .toList()
      ..shuffle(rnd);
    picked = pool.take(2).toList();
    _startPassage();
  }

  void _startPassage() {
    reading = true;
    qIdx = 0;
    chosen = null;
    final p = picked[pIdx];
    qs = p.questions.map((q) {
      final opts = [...q.options]..shuffle(rnd);
      return _ShuffledQ(q.q, opts, opts.indexOf(q.options.first));
    }).toList();
    sw
      ..reset()
      ..start();
  }

  void _doneReading() {
    Sound.I.play(Sfx.go, volume: 0.5);
    sw.stop();
    totalMs += sw.elapsedMilliseconds;
    totalChars += picked[pIdx].text.replaceAll(RegExp(r'\s'), '').length;
    setState(() => reading = false);
  }

  void _choose(int i) {
    if (chosen != null) return;
    final ok = i == qs[qIdx].answer;
    Sound.I.feedback(ok);
    setState(() {
      chosen = i;
      totalQ++;
      if (ok) correct++;
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        chosen = null;
        qIdx++;
        if (qIdx >= qs.length) {
          pIdx++;
          if (pIdx >= picked.length) {
            _finish();
          } else {
            _startPassage();
          }
        }
      });
    });
  }

  void _finish() {
    final minutes = max(totalMs, 1) / 60000;
    final cpm = (totalChars / minutes).round();
    final acc = ratio(correct, totalQ);
    widget.onFinish(GameResult(
      score: (cpm * acc / 5).round(),
      accuracy: acc,
      detail: '분당 $cpm자 · 이해도 ${(acc * 100).round()}% · 유효 속도 ${(cpm * acc).round()}자/분',
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (pIdx >= picked.length) return const SizedBox();
    final p = picked[pIdx];
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final step = pIdx * 2 + (reading ? 0 : 1);
    return Column(
      children: [
        GameHeader(
          progress: step / (picked.length * 2),
          left: '글 ${pIdx + 1} / ${picked.length}',
          right: reading ? '읽는 중' : '문제 ${qIdx + 1} / ${qs.length}',
        ),
        Expanded(
          child: reading
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title,
                          style: tt.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Text(p.text,
                          style: tt.bodyLarge?.copyWith(
                              fontSize: 19, height: 1.8)),
                      const SizedBox(height: 12),
                      Text('※ 이해하면서 평소보다 조금 빠르게 읽어 보세요. 다 읽으면 글은 사라집니다.',
                          style: tt.bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(qs[qIdx].q,
                          style: tt.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 20),
                      for (var i = 0; i < qs[qIdx].options.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SizedBox(
                            height: 60,
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                backgroundColor: chosen == null
                                    ? null
                                    : (i == qs[qIdx].answer
                                        ? Colors.green.shade300
                                        : (i == chosen
                                            ? Colors.red.shade300
                                            : null)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () => _choose(i),
                              child: Text(qs[qIdx].options[i],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 17)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
        if (reading)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: BigChoice(label: '다 읽었어요', onTap: _doneReading),
            ),
          ),
      ],
    );
  }
}
