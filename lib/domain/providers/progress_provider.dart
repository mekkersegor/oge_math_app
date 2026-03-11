import 'package:flutter/foundation.dart';
import '../../data/models/user_progress.dart';
import '../../data/repositories/progress_repository.dart';

/// Состояние прогресса пользователя (статистика ответов).
class ProgressProvider extends ChangeNotifier {
  ProgressProvider(this._repository);

  final ProgressRepository _repository;

  Future<void> load() async {
    await _repository.load();
    notifyListeners();
  }

  Future<void> addRecord(String taskId, String topicId, bool isCorrect) async {
    await _repository.addRecord(AnswerRecord(
      taskId: taskId,
      topicId: topicId,
      isCorrect: isCorrect,
      at: DateTime.now(),
    ));
    notifyListeners();
  }

  Map<String, TopicStats> getTopicStats() => _repository.getTopicStats();
  List<TopicStats> getWeakTopics() => _repository.getWeakTopics();
  int get totalAnswered => _repository.totalAnswered;
  int get totalCorrect => _repository.totalCorrect;
  double get overallSuccessRate => _repository.overallSuccessRate;
  int get topicsStudiedCount => _repository.topicsStudiedCount;
  int get trapsViewedCount => _repository.trapsViewedCount;
  List<int> getCorrectAnswersByDayLast7Days() => _repository.getCorrectAnswersByDayLast7Days();

  Future<void> markTrapViewed(String trapId) async {
    await _repository.addViewedTrap(trapId);
    notifyListeners();
  }

  Future<bool> hasSeenOnboarding() => _repository.hasSeenOnboarding();
  Future<void> setOnboardingSeen() => _repository.setOnboardingSeen();
}
