import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import 'common.dart';

typedef Cell = (int, int);

List<Cell> _norm(Iterable<Cell> c) {
  final mx = c.map((e) => e.$1).reduce((a, b) => a < b ? a : b);
  final my = c.map((e) => e.$2).reduce((a, b) => a < b ? a : b);
  final l = c.map((e) => (e.$1 - mx, e.$2 - my)).toList()
    ..sort((a, b) => a.$2 != b.$2 ? a.$2 - b.$2 : a.$1 - b.$1);
  return l;
}

String _key(Iterable<Cell> c) =>
    _norm(c).map((e) => '${e.$1},${e.$2}').join(';');

List<Cell> _rot(List<Cell> c, int times) {
  var r = c;
  for (var i = 0; i < times; i++) {
    r = r.map((e) => (e.$2, -e.$1)).toList();
  }
  return r;
}

List<Cell> _mirror(List<Cell> c) => c.map((e) => (-e.$1, e.$2)).toList();

/// 돌린 도형 찾기: 오른쪽 도형이 왼쪽 도형을 돌린 것인지, 뒤집힌 것인지 판단. (공간)
class RotationGame extends StatefulWidget {
  final int level;
  final void Function(GameResult) onFinish;
  const RotationGame({super.key, required this.level, required this.onFinish});

  @override
  State<RotationGame> createState() => _RotationGameState();
}

class _RotationGameState extends State<RotationGame>
    with TimedGame, FlashFeedback {
  final rnd = Random();
  List<Cell> a = [], b = [];
  bool same = true;
  int correct = 0, wrong = 0;

  int get k => 4 + widget.level ~/ 3;

  @override
  void initState() {
    super.initState();
    _next();
    startTimer(45000, _end);
  }

  List<Cell> _shape() {
    final s = <Cell>{(0, 0)};
    const dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)];
    while (s.length < k) {
      final base = s.elementAt(rnd.nextInt(s.length));
      final d = dirs[rnd.nextInt(4)];
      s.add((base.$1 + d.$1, base.$2 + d.$2));
    }
    return s.toList();
  }

  void _next() {
    while (true) {
      final shape = _shape();
      final rotKeys = {for (var i = 0; i < 4; i++) _key(_rot(shape, i))};
      final mirrored = _mirror(shape);
      if (rotKeys.contains(_key(mirrored))) continue; // 대칭이라 구분 불가
      same = rnd.nextBool();
      final turns = 1 + rnd.nextInt(3);
      a = _norm(shape);
      b = _norm(_rot(same ? shape : mirrored, turns));
      return;
    }
  }

  void _answer(bool sayingSame) {
    if (ended) return;
    final ok = sayingSame == same;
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
      score: max(0, correct * 12 - wrong * 6),
      accuracy: ratio(correct, correct + wrong),
      detail: '정답 $correct · 오답 $wrong · 블록 $k개',
    ));
  }

  Widget _view(List<Cell> cells, Color color) {
    final w = cells.map((e) => e.$1).reduce((x, y) => x > y ? x : y) + 1;
    final h = cells.map((e) => e.$2).reduce((x, y) => x > y ? x : y) + 1;
    final set = cells.toSet();
    const s = 22.0;
    return SizedBox(
      width: 170,
      height: 170,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var y = 0; y < h; y++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var x = 0; x < w; x++)
                    Container(
                      width: s,
                      height: s,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: set.contains((x, y)) ? color : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        GameHeader(
            progress: timeLeftRatio,
            left: timeLeftText,
            right: '점수 ${max(0, correct * 12 - wrong * 6)}'),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('오른쪽은 왼쪽을 「돌리기만」 한 모양인가요?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
        ),
        Expanded(
          child: Center(
            child: flashFrame(
              FittedBox(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _view(a, cs.primary),
                    const SizedBox(width: 12),
                    _view(b, cs.tertiary),
                  ],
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
                    label: '같은 모양',
                    height: 80,
                    onTap: () => _answer(true))),
            const SizedBox(width: 12),
            Expanded(
                child: BigChoice(
                    label: '뒤집힌 모양',
                    height: 80,
                    onTap: () => _answer(false))),
          ]),
        ),
      ],
    );
  }
}
