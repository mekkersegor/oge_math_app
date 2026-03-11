import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_progress.dart';

const _keyRecords = 'oge_answer_records';
const _keyOnboardingSeen = 'oge_onboarding_seen';
const _keyViewedTraps = 'oge_viewed_traps';

/// Репозиторий прогресса: сохраняет и загружает статистику ответов.
class ProgressRepository {
  List<AnswerRecord> _records = [];
  List<AnswerRecord> get records => List.unmodifiable(_records);
  final Set<String> _viewedTrapIds = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyRecords);
    if (json == null) {
      _records = [];
    } else {
      try {
        final list = jsonDecode(json) as List<dynamic>;
        _records = list.map((e) => AnswerRecord.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {
        _records = [];
      }
    }
    final trapsJson = prefs.getString(_keyViewedTraps);
    _viewedTrapIds.clear();
    if (trapsJson != null) {
      try {
        final list = jsonDecode(trapsJson) as List<dynamic>;
        _viewedTrapIds.addAll(list.map((e) => e as String));
      } catch (_) {}
    }
  }

  Future<void> addRecord(AnswerRecord record) async {
    _records.add(record);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _records.map((e) => e.toJson()).toList();
    await prefs.setString(_keyRecords, jsonEncode(list));
  }

  Map<String, TopicStats> getTopicStats() {
    final map = <String, Map<String, int>>{};
    for (final r in _records) {
      map.putIfAbsent(r.topicId, () => {'total': 0, 'correct': 0});
      map[r.topicId]!['total'] = map[r.topicId]!['total']! + 1;
      if (r.isCorrect) map[r.topicId]!['correct'] = map[r.topicId]!['correct']! + 1;
    }
    return map.map((id, v) => MapEntry(id, TopicStats(topicId: id, total: v['total']!, correct: v['correct']!)));
  }

  List<TopicStats> getWeakTopics() {
    final stats = getTopicStats().values.where((s) => s.total >= 3 && s.successRate < 0.6).toList();
    stats.sort((a, b) => a.successRate.compareTo(b.successRate));
    return stats;
  }

  int get totalAnswered => _records.length;
  int get totalCorrect => _records.where((r) => r.isCorrect).length;
  double get overallSuccessRate => totalAnswered == 0 ? 0.0 : totalCorrect / totalAnswered;

  /// Количество тем, по которым есть хотя бы один ответ.
  int get topicsStudiedCount => getTopicStats().length;

  /// Количество уникально просмотренных ловушек.
  int get trapsViewedCount => _viewedTrapIds.length;

  Future<void> addViewedTrap(String trapId) async {
    if (_viewedTrapIds.contains(trapId)) return;
    _viewedTrapIds.add(trapId);
    await _saveViewedTraps();
  }

  Future<void> _saveViewedTraps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyViewedTraps, jsonEncode(_viewedTrapIds.toList()));
  }

  /// Число правильных ответов по дням за последние 7 дней (индекс 0 — 6 дней назад, 6 — сегодня).
  List<int> getCorrectAnswersByDayLast7Days() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = List<int>.filled(7, 0);
    for (final r in _records) {
      if (!r.isCorrect) continue;
      final day = DateTime(r.at.year, r.at.month, r.at.day);
      final diff = today.difference(day).inDays;
      if (diff >= 0 && diff < 7) result[6 - diff] += 1;
    }
    return result;
  }

  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingSeen) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingSeen, true);
  }
}
