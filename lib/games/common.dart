import 'dart:async';

import 'package:flutter/material.dart';

import '../data/sound.dart';
import '../theme.dart';

/// 제한 시간이 있는 게임용. ended 가 true 가 되면 입력을 막는다.
mixin TimedGame<T extends StatefulWidget> on State<T> {
  Timer? gameTimer;
  int totalMs = 45000;
  int leftMs = 45000;
  bool ended = false;

  void startTimer(int ms, VoidCallback onEnd) {
    totalMs = ms;
    leftMs = ms;
    gameTimer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => leftMs -= 100);
      if (leftMs <= 0 && !ended) {
        ended = true;
        t.cancel();
        onEnd();
      }
    });
  }

  double get timeLeftRatio => (leftMs / totalMs).clamp(0.0, 1.0);
  String get timeLeftText => '${(leftMs / 1000).ceil().clamp(0, 999)}초';

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }
}

/// 정답/오답 시 테두리를 잠깐 초록/빨강으로 깜빡인다.
mixin FlashFeedback<T extends StatefulWidget> on State<T> {
  Color? flashColor;
  Timer? _flashTimer;

  void flash(bool ok) {
    _flashTimer?.cancel();
    Sound.I.feedback(ok);
    setState(() => flashColor = ok ? Colors.green : Colors.red);
    _flashTimer = Timer(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => flashColor = null);
    });
  }

  Widget flashFrame(Widget child) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          border: Border.all(
              color: flashColor ?? Colors.transparent, width: 4),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.all(8),
        child: child,
      );

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }
}

class GameHeader extends StatelessWidget {
  final double? progress;
  final String left;
  final String right;
  const GameHeader(
      {super.key, this.progress, required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final ts = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.w800);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(left, style: ts), Text(right, style: ts)],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: Brand.primary,
                backgroundColor: Brand.primary.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }
}

class BigChoice extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final double height;
  const BigChoice(
      {super.key,
      required this.label,
      this.onTap,
      this.color,
      this.textColor,
      this.height = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color ??
              (Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : Theme.of(context).colorScheme.surfaceContainerHigh),
          foregroundColor: textColor ?? Theme.of(context).colorScheme.onSurface,
          elevation: 0,
          shadowColor: Colors.transparent,
          side: BorderSide(
              color: Brand.primary.withValues(alpha: 0.12), width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: onTap,
        child: Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

/// 2열 보기 버튼 그리드
class ChoiceGrid extends StatelessWidget {
  final List<String> labels;
  final void Function(int index) onTap;
  const ChoiceGrid({super.key, required this.labels, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < labels.length; i += 2) {
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Expanded(child: BigChoice(label: labels[i], onTap: () => onTap(i))),
          const SizedBox(width: 12),
          Expanded(
              child: i + 1 < labels.length
                  ? BigChoice(
                      label: labels[i + 1], onTap: () => onTap(i + 1))
                  : const SizedBox()),
        ]),
      ));
    }
    return Column(children: rows);
  }
}

double ratio(int a, int total) => total == 0 ? 0 : a / total;
