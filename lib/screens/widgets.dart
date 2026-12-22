import 'dart:math';

import 'package:flutter/material.dart';

import '../data/sound.dart';
import '../data/store.dart';
import '../models.dart';
import '../theme.dart';
import 'play_screen.dart';

void openGame(BuildContext context, GameInfo game,
    {List<GameInfo> plan = const []}) {
  Sound.I.play(Sfx.tap, volume: 0.5);
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, __, ___) => PlayScreen(game: game, plan: plan),
    transitionsBuilder: (_, a, __, child) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  ));
}

/// 영역 색 그라데이션이 들어간 둥근 아이콘 타일
class GradientIcon extends StatelessWidget {
  final Domain domain;
  final IconData icon;
  final double size;
  const GradientIcon(
      {super.key, required this.domain, required this.icon, this.size = 48});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: domain.gradient,
          borderRadius: BorderRadius.circular(size * 0.32),
          boxShadow: [
            BoxShadow(
                color: domain.color.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.52),
      );
}

/// 흰 카드 + 부드러운 그림자
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final EdgeInsets margin;
  const SoftCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.margin = EdgeInsets.zero,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final light = Theme.of(context).brightness == Brightness.light;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: light ? Colors.white : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        boxShadow: Brand.softShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class GameTile extends StatelessWidget {
  final GameInfo game;
  final bool done;
  final List<GameInfo> plan;
  final int? step;
  const GameTile(
      {super.key,
      required this.game,
      this.done = false,
      this.plan = const [],
      this.step});

  @override
  Widget build(BuildContext context) {
    final lv = Store.I.level(game.id);
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      onTap: () => openGame(context, game, plan: plan),
      child: Row(children: [
        GradientIcon(domain: game.domain, icon: game.icon, size: 52),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(game.name,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Row(children: [
                _Pill(text: game.domain.label, color: game.domain.color),
                const SizedBox(width: 6),
                _Pill(text: 'Lv.$lv', color: cs.onSurfaceVariant),
              ]),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: done
              ? Container(
                  key: const ValueKey('done'),
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                      color: Color(0xFF22C55E), shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded,
                      color: Colors.white, size: 22),
                )
              : Container(
                  key: const ValueKey('play'),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: Brand.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Brand.primary, size: 24),
                ),
        ),
      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill({required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
        child: Row(children: [
          Expanded(
            child: Text(text,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900, fontSize: 18)),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const PageHeader(this.title, {super.key, this.subtitle});
  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (subtitle != null)
            Text(subtitle!,
                style: tt.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          Text(title,
              style: tt.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900, letterSpacing: -0.5)),
        ]),
      ),
      IconButton.filledTonal(
        onPressed: () => showSettings(context),
        icon: const Icon(Icons.tune_rounded),
        tooltip: '설정',
      ),
    ]);
  }
}

/// 진행률 원형 링
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final Widget center;
  final Color color;
  final Color track;
  const ProgressRing(
      {super.key,
      required this.value,
      required this.center,
      this.size = 96,
      this.color = Colors.white,
      this.track = const Color(0x40FFFFFF)});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(v, color, track),
            child: Center(child: center),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color color, track;
  _RingPainter(this.v, this.color, this.track);
  @override
  void paint(Canvas c, Size s) {
    const w = 10.0;
    final r = Rect.fromLTWH(w / 2, w / 2, s.width - w, s.height - w);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    c.drawArc(r, 0, 2 * pi, false, p..color = track);
    if (v > 0) c.drawArc(r, -pi / 2, 2 * pi * v, false, p..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v;
}

void showSettings(BuildContext context) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => StatefulBuilder(
      builder: (c, set) {
        final s = Sound.I;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('설정',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              SwitchListTile(
                secondary: const Icon(Icons.music_note_rounded),
                title: const Text('배경음악'),
                value: s.musicOn,
                onChanged: (v) async {
                  await s.setMusic(v);
                  set(() {});
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_rounded),
                title: const Text('효과음'),
                value: s.sfxOn,
                onChanged: (v) async {
                  await s.setSfx(v);
                  set(() {});
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.vibration_rounded),
                title: const Text('진동'),
                subtitle: const Text('휴대폰에서만 작동해요'),
                value: s.hapticOn,
                onChanged: (v) async {
                  await s.setHaptic(v);
                  set(() {});
                },
              ),
            ]),
          ),
        );
      },
    ),
  );
}

/// 축하 꽃가루 (레벨 업·최고 기록 때)
class Confetti extends StatefulWidget {
  const Confetti({super.key});
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2600))
    ..forward();
  final rnd = Random();
  late final List<_Bit> bits = List.generate(
      70,
      (_) => _Bit(
            x: rnd.nextDouble(),
            vx: (rnd.nextDouble() - 0.5) * 0.4,
            vy: 0.5 + rnd.nextDouble() * 0.8,
            delay: rnd.nextDouble() * 0.25,
            spin: (rnd.nextDouble() - 0.5) * 12,
            size: 6 + rnd.nextDouble() * 7,
            color: const [
              Brand.primary,
              Brand.violet,
              Brand.pink,
              Color(0xFFFFC53D),
              Color(0xFF22C55E),
              Color(0xFF38BDF8),
            ][rnd.nextInt(6)],
          ));

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) =>
              CustomPaint(painter: _ConfettiPainter(bits, c.value), size: Size.infinite),
        ),
      );
}

class _Bit {
  final double x, vx, vy, delay, spin, size;
  final Color color;
  _Bit(
      {required this.x,
      required this.vx,
      required this.vy,
      required this.delay,
      required this.spin,
      required this.size,
      required this.color});
}

class _ConfettiPainter extends CustomPainter {
  final List<_Bit> bits;
  final double t;
  _ConfettiPainter(this.bits, this.t);
  @override
  void paint(Canvas canvas, Size s) {
    for (final b in bits) {
      final tt = ((t - b.delay) / (1 - b.delay)).clamp(0.0, 1.0);
      if (tt <= 0) continue;
      final x = (b.x + b.vx * tt) * s.width;
      final y = -20 + (b.vy * tt + 0.9 * tt * tt) * s.height;
      final paint = Paint()
        ..color = b.color.withValues(alpha: (1 - tt * tt).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.spin * tt);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset.zero, width: b.size, height: b.size * 0.6),
              const Radius.circular(2)),
          paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter o) => o.t != t;
}
