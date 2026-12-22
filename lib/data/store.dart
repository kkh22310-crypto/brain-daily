import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SessionRecord {
  final String gameId;
  final DateTime date;
  final int score;
  final double accuracy;
  final int level;

  SessionRecord({
    required this.gameId,
    required this.date,
    required this.score,
    required this.accuracy,
    required this.level,
  });

  Map<String, dynamic> toJson() => {
        'g': gameId,
        'd': date.toIso8601String(),
        's': score,
        'a': accuracy,
        'l': level,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> j) => SessionRecord(
        gameId: j['g'] as String,
        date: DateTime.parse(j['d'] as String),
        score: (j['s'] as num).toInt(),
        accuracy: (j['a'] as num).toDouble(),
        level: (j['l'] as num).toInt(),
      );
}

class RecordOutcome {
  final int oldLevel;
  final int newLevel;
  final int best;
  final bool isBest;
  const RecordOutcome(
      {required this.oldLevel,
      required this.newLevel,
      required this.best,
      required this.isBest});
}

/// 기기 안에 모든 기록을 저장한다. (로그인 없음)
class Store extends ChangeNotifier {
  Store._();
  static final Store I = Store._();

  static const maxLevel = 10;

  SharedPreferences? _p;
  final List<SessionRecord> sessions = [];
  final Map<String, int> levels = {};
  final Map<String, Set<String>> habits = {};

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    try {
      final s = _p!.getString('sessions');
      if (s != null) {
        for (final e in jsonDecode(s) as List) {
          sessions.add(
              SessionRecord.fromJson(Map<String, dynamic>.from(e as Map)));
        }
      }
      final l = _p!.getString('levels');
      if (l != null) {
        (jsonDecode(l) as Map).forEach((k, v) {
          levels[k as String] = (v as num).toInt();
        });
      }
      final h = _p!.getString('habits');
      if (h != null) {
        (jsonDecode(h) as Map).forEach((k, v) {
          habits[k as String] = (v as List).map((e) => e as String).toSet();
        });
      }
    } catch (_) {
      // 저장 데이터가 깨졌으면 비어 있는 상태로 시작한다.
    }
  }

  Future<void> _save() async {
    await _p?.setString(
        'sessions', jsonEncode(sessions.map((e) => e.toJson()).toList()));
    await _p?.setString('levels', jsonEncode(levels));
    await _p?.setString('habits',
        jsonEncode(habits.map((k, v) => MapEntry(k, v.toList()))));
  }

  int level(String id) => levels[id] ?? 1;

  List<SessionRecord> history(String id) =>
      sessions.where((s) => s.gameId == id).toList();

  int best(String id) => history(id).fold(0, (m, s) => max(m, s.score));

  /// 정답률 85% 이상이면 레벨 올림, 60% 미만이면 내림.
  Future<RecordOutcome> record(String id, GameResult r) async {
    final old = level(id);
    final prevBest = best(id);
    sessions.add(SessionRecord(
        gameId: id,
        date: DateTime.now(),
        score: r.score,
        accuracy: r.accuracy,
        level: old));
    var nl = old;
    if (r.accuracy >= 0.85) {
      nl++;
    } else if (r.accuracy < 0.6) {
      nl--;
    }
    nl = nl.clamp(1, maxLevel);
    levels[id] = nl;
    await _save();
    notifyListeners();
    return RecordOutcome(
      oldLevel: old,
      newLevel: nl,
      best: max(prevBest, r.score),
      isBest: r.score > prevBest && r.score > 0,
    );
  }

  Set<String> playedOn(DateTime d) {
    final k = dayKey(d);
    return sessions
        .where((s) => dayKey(s.date) == k)
        .map((s) => s.gameId)
        .toSet();
  }

  int get streak {
    var d = DateTime.now();
    if (playedOn(d).isEmpty) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (playedOn(d).isNotEmpty) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  int get activeDays => sessions.map((s) => dayKey(s.date)).toSet().length;

  /// 날짜마다 바뀌는 오늘의 훈련 4개 (영역이 겹치지 않게).
  List<GameInfo> todayPlan(List<GameInfo> all) {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final list = [...all]..shuffle(Random(seed));
    final picked = <GameInfo>[];
    final used = <Domain>{};
    for (final g in list) {
      if (picked.length >= 4) break;
      if (used.add(g.domain)) picked.add(g);
    }
    return picked;
  }

  Set<String> habitsOn(DateTime d) => habits[dayKey(d)] ?? <String>{};

  Future<void> toggleHabit(String id) async {
    final k = dayKey(DateTime.now());
    final s = habits.putIfAbsent(k, () => <String>{});
    if (!s.remove(id)) s.add(id);
    await _save();
    notifyListeners();
  }

  Future<void> resetAll() async {
    sessions.clear();
    levels.clear();
    habits.clear();
    await _save();
    notifyListeners();
  }
}
