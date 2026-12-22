import 'package:flutter/material.dart';

enum Domain {
  memory,
  attention,
  flexibility,
  speed,
  reasoning,
  spatial,
  language,
  math,
}

extension DomainInfo on Domain {
  String get label => switch (this) {
        Domain.memory => '기억력',
        Domain.attention => '집중력',
        Domain.flexibility => '전환력',
        Domain.speed => '처리속도',
        Domain.reasoning => '추론력',
        Domain.spatial => '공간력',
        Domain.language => '읽기',
        Domain.math => '계산력',
      };

  Color get color => switch (this) {
        Domain.memory => const Color(0xFF7C3AED),
        Domain.attention => const Color(0xFFDC2626),
        Domain.flexibility => const Color(0xFFEA580C),
        Domain.speed => const Color(0xFF0891B2),
        Domain.reasoning => const Color(0xFF2563EB),
        Domain.spatial => const Color(0xFF059669),
        Domain.language => const Color(0xFFDB2777),
        Domain.math => const Color(0xFFCA8A04),
      };
}

class GameResult {
  final int score;
  final double accuracy; // 0..1
  final String detail;
  const GameResult(
      {required this.score, required this.accuracy, this.detail = ''});
}

typedef GameBuilder = Widget Function(
    int level, void Function(GameResult result) onFinish);

class GameInfo {
  final String id;
  final String name;
  final String short;
  final String howTo;
  final Domain domain;
  final IconData icon;
  final GameBuilder builder;

  const GameInfo({
    required this.id,
    required this.name,
    required this.short,
    required this.howTo,
    required this.domain,
    required this.icon,
    required this.builder,
  });
}
