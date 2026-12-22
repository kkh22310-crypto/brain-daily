import 'dart:async';

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../models.dart';

enum _Stage { intro, countdown, playing, result }

class PlayScreen extends StatefulWidget {
  final GameInfo game;
  final List<GameInfo> plan;
  const PlayScreen({super.key, required this.game, this.plan = const []});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  _Stage stage = _Stage.intro;
  int count = 3;
  int attempt = 0;
  Timer? timer;
  GameResult? result;
  RecordOutcome? outcome;
  bool finishing = false;

  GameInfo get game => widget.game;

  void _start() {
    timer?.cancel();
    setState(() {
      stage = _Stage.countdown;
      count = 3;
      finishing = false;
    });
    timer = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (count <= 1) {
        t.cancel();
        setState(() {
          stage = _Stage.playing;
          attempt++;
        });
      } else {
        setState(() => count--);
      }
    });
  }

  Future<void> _finish(GameResult r) async {
    if (finishing) return;
    finishing = true;
    final o = await Store.I.record(game.id, r);
    if (!mounted) return;
    setState(() {
      result = r;
      outcome = o;
      stage = _Stage.result;
    });
  }

  GameInfo? get _nextInPlan {
    final played = Store.I.playedOn(DateTime.now());
    for (final g in widget.plan) {
      if (!played.contains(g.id)) return g;
    }
    return null;
  }

  Future<bool> _confirmQuit() async {
    if (stage != _Stage.playing) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('그만할까요?'),
        content: const Text('지금 판의 기록은 저장되지 않아요.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('계속하기')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('그만하기')),
        ],
      ),
    );
    return ok == true;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(game.name),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () async {
            final nav = Navigator.of(context);
            if (await _confirmQuit()) nav.pop();
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (stage) {
              _Stage.intro => _intro(context),
              _Stage.countdown => Center(
                  child: Text('$count',
                      style: const TextStyle(
                          fontSize: 120, fontWeight: FontWeight.w900))),
              _Stage.playing => KeyedSubtree(
                  key: ValueKey(attempt),
                  child: game.builder(Store.I.level(game.id), _finish)),
              _Stage.result => _result(context),
            },
          ),
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final c = game.domain.color;
    final best = Store.I.best(game.id);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 12),
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: c.withValues(alpha: 0.15),
            foregroundColor: c,
            child: Icon(game.icon, size: 48),
          ),
        ),
        const SizedBox(height: 16),
        Center(
            child: Text(game.name,
                style:
                    tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
        const SizedBox(height: 6),
        Center(
          child: Text(
              '${game.domain.label} · Lv.${Store.I.level(game.id)}${best > 0 ? ' · 최고 $best점' : ''}',
              style: tt.bodyMedium?.copyWith(color: c)),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('하는 방법',
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(game.howTo, style: tt.bodyLarge?.copyWith(height: 1.7)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 58,
          child: FilledButton(
            onPressed: _start,
            child: const Text('시작',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }

  Widget _result(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = result!;
    final o = outcome!;
    final next = _nextInPlan;
    final pct = (r.accuracy * 100).round();
    final String levelMsg;
    if (o.newLevel > o.oldLevel) {
      levelMsg = '레벨 업! Lv.${o.oldLevel} → Lv.${o.newLevel}';
    } else if (o.newLevel < o.oldLevel) {
      levelMsg = '다음 판은 조금 쉽게: Lv.${o.oldLevel} → Lv.${o.newLevel}';
    } else {
      levelMsg = 'Lv.${o.newLevel} 유지 (정답률 85% 이상이면 레벨 업)';
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 12),
        if (o.isBest)
          Center(
            child: Chip(
              avatar: const Text('🏆'),
              label: const Text('최고 기록!'),
              backgroundColor: Colors.amber.shade100,
            ),
          ),
        Center(
          child: Text('${r.score}',
              style: tt.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900, color: cs.primary)),
        ),
        Center(child: Text('점', style: tt.titleMedium)),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row('정답률', '$pct%'),
                _row('최고 점수', '${o.best}점'),
                if (r.detail.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(r.detail, style: tt.bodyMedium),
                  ),
                const Divider(height: 24),
                Text(levelMsg,
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (next != null)
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) =>
                          PlayScreen(game: next, plan: widget.plan))),
              icon: const Icon(Icons.arrow_forward),
              label: Text('다음 훈련: ${next.name}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
        if (next == null && widget.plan.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
                child: Text('🎉 오늘의 훈련을 모두 마쳤어요!',
                    style: tt.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800))),
          ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                  onPressed: _start, child: const Text('다시 하기')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('홈으로')),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(fontSize: 16)),
            Text(v,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
      );
}
