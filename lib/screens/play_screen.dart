import 'dart:async';

import 'package:flutter/material.dart';

import '../data/sound.dart';
import '../data/store.dart';
import '../models.dart';
import '../theme.dart';
import 'widgets.dart';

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
    Sound.I.setInGame(true);
    Sound.I.play(Sfx.count);
    setState(() {
      stage = _Stage.countdown;
      count = 3;
      finishing = false;
    });
    timer = Timer.periodic(const Duration(milliseconds: 750), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (count <= 1) {
        t.cancel();
        Sound.I.play(Sfx.go);
        setState(() {
          stage = _Stage.playing;
          attempt++;
        });
      } else {
        Sound.I.play(Sfx.count);
        setState(() => count--);
      }
    });
  }

  Future<void> _finish(GameResult r) async {
    if (finishing) return;
    finishing = true;
    final o = await Store.I.record(game.id, r);
    if (!mounted) return;
    Sound.I.setInGame(false);
    Sound.I.play(o.newLevel > o.oldLevel || o.isBest ? Sfx.levelup : Sfx.finish);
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
    Sound.I.setInGame(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(game.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () async {
            final nav = Navigator.of(context);
            if (await _confirmQuit()) {
              Sound.I.setInGame(false);
              nav.pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: switch (stage) {
                _Stage.intro => KeyedSubtree(
                    key: const ValueKey('intro'), child: _intro(context)),
                _Stage.countdown => Center(
                    key: const ValueKey('count'),
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(count),
                      tween: Tween(begin: 1.6, end: 1.0),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutBack,
                      builder: (_, s, child) =>
                          Transform.scale(scale: s, child: child),
                      child: ShaderMask(
                        shaderCallback: (r) => Brand.gradient.createShader(r),
                        child: Text('$count',
                            style: const TextStyle(
                                fontSize: 140,
                                color: Colors.white,
                                fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ),
                _Stage.playing => KeyedSubtree(
                    key: ValueKey('play$attempt'),
                    child: game.builder(Store.I.level(game.id), _finish)),
                _Stage.result => KeyedSubtree(
                    key: ValueKey('result$attempt'), child: _result(context)),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final best = Store.I.best(game.id);
    final lv = Store.I.level(game.id);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28),
          decoration: BoxDecoration(
            gradient: game.domain.gradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                  color: game.domain.color.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10)),
            ],
          ),
          child: Column(children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle),
              child: Icon(game.icon, size: 46, color: Colors.white),
            ),
            const SizedBox(height: 14),
            Text(game.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _whitePill(game.domain.label),
              const SizedBox(width: 6),
              _whitePill('Lv.$lv'),
              if (best > 0) ...[
                const SizedBox(width: 6),
                _whitePill('최고 $best'),
              ],
            ]),
          ]),
        ),
        const SizedBox(height: 18),
        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.lightbulb_rounded, color: game.domain.color),
                const SizedBox(width: 8),
                Text('하는 방법',
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 10),
              Text(game.howTo, style: tt.bodyLarge?.copyWith(height: 1.75)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _GradientButton(label: '시작하기', onTap: _start),
      ],
    );
  }

  Widget _whitePill(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(20)),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      );

  int _stars(double acc) => acc >= 0.9 ? 3 : (acc >= 0.75 ? 2 : (acc >= 0.5 ? 1 : 0));

  Widget _result(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = result!;
    final o = outcome!;
    final next = _nextInPlan;
    final pct = (r.accuracy * 100).round();
    final stars = _stars(r.accuracy);
    final up = o.newLevel > o.oldLevel;
    final down = o.newLevel < o.oldLevel;
    final celebrate = up || o.isBest;
    final title = switch (stars) {
      3 => '완벽해요!',
      2 => '아주 좋아요!',
      1 => '좋아요!',
      _ => '다음엔 더 잘할 거예요',
    };

    return Stack(children: [
      ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 450 + i * 200),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: 4, right: 4, top: i == 1 ? 0 : 14),
                    child: Icon(Icons.star_rounded,
                        size: i == 1 ? 72 : 56,
                        color: i < stars
                            ? const Color(0xFFFFC53D)
                            : cs.outlineVariant),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Center(
              child: Text(title,
                  style:
                      tt.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
          const SizedBox(height: 6),
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: r.score.toDouble()),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => ShaderMask(
                shaderCallback: (rect) => Brand.gradient.createShader(rect),
                child: Text('${v.round()}',
                    style: const TextStyle(
                        fontSize: 72,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1.1)),
              ),
            ),
          ),
          Center(child: Text('점', style: tt.titleMedium)),
          if (o.isBest)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFF4D6),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text('🏆 최고 기록 경신!',
                      style: TextStyle(
                          color: Color(0xFFB7791F),
                          fontWeight: FontWeight.w900)),
                ),
              ),
            ),
          const SizedBox(height: 20),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: _metric(context, '정답률', '$pct%')),
                  Expanded(child: _metric(context, '최고 점수', '${o.best}')),
                  Expanded(child: _metric(context, '레벨', 'Lv.${o.newLevel}')),
                ]),
                if (r.detail.isNotEmpty) ...[
                  const Divider(height: 28),
                  Text(r.detail,
                      style: tt.bodyMedium
                          ?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: up
                  ? const Color(0xFFDCFCE7)
                  : (down ? const Color(0xFFFFEDD5) : cs.surfaceContainerHigh),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(
                  up
                      ? Icons.trending_up_rounded
                      : (down
                          ? Icons.trending_down_rounded
                          : Icons.trending_flat_rounded),
                  color: up
                      ? const Color(0xFF15803D)
                      : (down ? const Color(0xFFC2410C) : cs.onSurfaceVariant)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  up
                      ? '레벨 업! 다음 판은 Lv.${o.newLevel}로 더 어려워져요'
                      : (down
                          ? '다음 판은 Lv.${o.newLevel}로 조금 쉽게 해볼게요'
                          : '정답률 85% 이상이면 레벨이 올라가요'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: Brand.ink),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          if (next != null)
            _GradientButton(
              label: '다음 훈련: ${next.name}',
              icon: Icons.arrow_forward_rounded,
              onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) =>
                          PlayScreen(game: next, plan: widget.plan))),
            ),
          if (next == null && widget.plan.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Center(
                  child: Text('🎉 오늘의 훈련을 모두 마쳤어요!',
                      style: tt.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900))),
            ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 54,
                child: OutlinedButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('다시 하기')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 54,
                child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('홈으로')),
              ),
            ),
          ]),
        ],
      ),
      if (celebrate) const Positioned.fill(child: Confetti()),
    ]);
  }

  Widget _metric(BuildContext context, String k, String v) {
    final tt = Theme.of(context).textTheme;
    return Column(children: [
      Text(v, style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 2),
      Text(k,
          style: tt.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]);
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const _GradientButton({required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) => Container(
        height: 58,
        decoration: BoxDecoration(
          gradient: Brand.gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Brand.primary.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: Colors.white),
                ],
              ]),
            ),
          ),
        ),
      );
}
