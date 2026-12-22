import 'package:flutter/material.dart';

import '../models.dart';
import 'flash_game.dart';
import 'math_game.dart';
import 'nback_game.dart';
import 'reading_game.dart';
import 'rotation_game.dart';
import 'rule_game.dart';
import 'sequence_game.dart';
import 'stroop_game.dart';
import 'switch_game.dart';

final allGames = <GameInfo>[
  GameInfo(
    id: 'nback',
    name: '몇 개 전 글자?',
    short: '지금 글자가 N개 전 글자와 같은지 기억',
    howTo:
        '글자가 하나씩 나타납니다.\n지금 글자가 N개 전에 나온 글자와 같으면 「같아요!」를 누르세요.\n다르면 아무것도 누르지 않습니다.\n잘하면 N이 커집니다.',
    domain: Domain.memory,
    icon: Icons.layers_outlined,
    builder: (level, onFinish) => NBackGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'sequence',
    name: '불빛 순서 기억',
    short: '켜진 칸의 순서를 그대로 따라 누르기',
    howTo:
        '칸에 차례대로 불이 켜집니다.\n불이 다 꺼지면 켜진 순서대로 칸을 누르세요.\n맞히면 다음 순서가 한 칸 길어집니다. (6라운드)',
    domain: Domain.memory,
    icon: Icons.grid_view_rounded,
    builder: (level, onFinish) =>
        SequenceGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'stroop',
    name: '색깔 vs 글자',
    short: '글자 뜻에 속지 말고 색깔 고르기',
    howTo:
        '「빨강」이라는 글자가 파란색으로 쓰여 있으면 「파랑」을 고르세요.\n레벨이 오르면 가끔 「뜻」을 고르라는 지시가 나옵니다.\n45초 동안 최대한 많이, 정확하게!',
    domain: Domain.attention,
    icon: Icons.palette_outlined,
    builder: (level, onFinish) => StroopGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'switch',
    name: '규칙이 바뀐다',
    short: '색깔 규칙과 모양 규칙을 빠르게 전환',
    howTo:
        '위에 표시된 규칙을 보세요.\n「색깔」 규칙이면 빨강/파랑을, 「모양」 규칙이면 동그라미/네모를 고릅니다.\n규칙은 예고 없이 바뀝니다. (45초)',
    domain: Domain.flexibility,
    icon: Icons.swap_horiz_rounded,
    builder: (level, onFinish) => SwitchGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'flash',
    name: '순간 포착',
    short: '아주 잠깐 보인 다른 글자 위치 찾기',
    howTo:
        '같은 글자들 사이에 다른 글자가 하나 섞여 아주 잠깐 보였다가 사라집니다.\n다른 글자가 있던 칸을 누르세요.\n레벨이 오를수록 보이는 시간이 짧아집니다. (12문제)',
    domain: Domain.speed,
    icon: Icons.flash_on_outlined,
    builder: (level, onFinish) => FlashGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'rule',
    name: '규칙 찾기',
    short: '수열의 규칙을 찾아 다음 수 고르기',
    howTo:
        '숫자들이 어떤 규칙으로 나열되어 있습니다.\n규칙을 찾아 다음에 올 수를 고르세요.\n레벨이 오르면 규칙이 복잡해집니다. (60초)',
    domain: Domain.reasoning,
    icon: Icons.psychology_outlined,
    builder: (level, onFinish) => RuleGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'rotation',
    name: '돌린 도형',
    short: '돌린 모양인지 뒤집힌 모양인지 판단',
    howTo:
        '오른쪽 도형이 왼쪽 도형을 「돌리기만」 한 것이면 「같은 모양」,\n거울처럼 뒤집혀 있으면 「뒤집힌 모양」을 고르세요. (45초)',
    domain: Domain.spatial,
    icon: Icons.rotate_90_degrees_ccw_outlined,
    builder: (level, onFinish) =>
        RotationGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'reading',
    name: '빠르게 읽고 이해하기',
    short: '읽기 속도와 이해도를 함께 측정',
    howTo:
        '짧은 글 두 편을 읽고 각각 문제 2개를 풉니다.\n다 읽으면 글은 사라지니 이해하며 읽으세요.\n점수 = 읽기 속도 × 이해도. 빨리만 읽으면 점수가 오르지 않아요.',
    domain: Domain.language,
    icon: Icons.menu_book_outlined,
    builder: (level, onFinish) => ReadingGame(level: level, onFinish: onFinish),
  ),
  GameInfo(
    id: 'math',
    name: '빠른 계산',
    short: '암산 문제를 빠르고 정확하게',
    howTo: '계산 결과를 보기에서 고르세요.\n레벨이 오르면 곱셈·나눗셈과 두 단계 계산이 나옵니다. (45초)',
    domain: Domain.math,
    icon: Icons.calculate_outlined,
    builder: (level, onFinish) => MathGame(level: level, onFinish: onFinish),
  ),
];

GameInfo gameById(String id) => allGames.firstWhere((g) => g.id == id);
