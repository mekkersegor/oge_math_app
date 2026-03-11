import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../core/utils/math_parser.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

/// Провайдер заданий: темы, текущая задача, проверка ответа, переход к следующей.
class TaskProvider extends ChangeNotifier {
  TaskProvider(this._repository);

  final TaskRepository _repository;

  List<Topic> _topics = [];
  List<Task> _tasks = [];
  Topic? _currentTopic;
  int _currentIndex = 0;
  bool? _lastCorrect;
  bool _answered = false;

  List<Topic> get topics => List.unmodifiable(_topics);
  List<Task> get tasks => List.unmodifiable(_tasks);
  Topic? get currentTopic => _currentTopic;
  int get currentIndex => _currentIndex;
  Task? get currentTask => _tasks.isEmpty ? null : _tasks[_currentIndex];
  bool? get lastCorrect => _lastCorrect;
  bool get answered => _answered;

  /// Загружает список тем и при наличии БД — все задания.
  Future<void> loadTasks() async {
    _topics = _repository.getTopics();
    // Гибридная загрузка: API → БД → JSON → зашитые задания.
    _tasks = await _repository.getTasksWithFallback();
    _currentIndex = 0;
    _lastCorrect = null;
    _answered = false;
    notifyListeners();
  }

  /// Выбирает задачу по id для решения.
  Future<void> selectTask(int taskId) async {
    final i = _tasks.indexWhere((t) => t.id == taskId);
    if (i >= 0) {
      _currentIndex = i;
    } else {
      final task = await _repository.getTaskById(taskId);
      if (task != null) {
        _tasks = [task];
        _currentIndex = 0;
      }
    }
    _currentTopic = currentTask != null ? _repository.getTopicById(currentTask!.topic) : null;
    _lastCorrect = null;
    _answered = false;
    notifyListeners();
  }

  /// Проверяет ответ пользователя с учётом погрешности (например, "5.0" и "5").
  /// Возвращает true, если ответ верный. Обновляет [lastCorrect] и [answered].
  bool checkAnswer(String userAnswer) {
    final task = currentTask;
    if (task == null) return false;
    final correct = isAnswerCorrect(userAnswer, task.correctAnswer);
    _lastCorrect = correct;
    _answered = true;
    notifyListeners();
    return correct;
  }

  /// Переходит к следующей задаче в списке.
  void nextTask() {
    if (_tasks.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _tasks.length;
    _lastCorrect = null;
    _answered = false;
    notifyListeners();
  }

  /// Загружает другую задачу из той же темы («решить ещё раз»).
  void loadSimilarTask() {
    final task = currentTask;
    if (task == null) return;
    final sameTopic = _repository.getTasksForTopic(task.topic);
    if (sameTopic.isEmpty) return;
    final others = sameTopic.where((t) => t.id != task.id).toList();
    if (others.isEmpty) {
      _lastCorrect = null;
      _answered = false;
      notifyListeners();
      return;
    }
    final similar = others[Random().nextInt(others.length)];
    final newIndex = _tasks.indexWhere((t) => t.id == similar.id);
    if (newIndex >= 0) {
      _currentIndex = newIndex;
    } else {
      _tasks = [similar];
      _currentIndex = 0;
    }
    _lastCorrect = null;
    _answered = false;
    notifyListeners();
  }

  /// Выбор темы: подставляет задания по теме и сбрасывает прогресс по ответу.
  void selectTopic(Topic topic) {
    _currentTopic = topic;
    _tasks = _repository.getTasksForTopic(topic.id);
    _currentIndex = 0;
    _lastCorrect = null;
    _answered = false;
    notifyListeners();
  }

  void setAnswerResult(bool correct) {
    _lastCorrect = correct;
    _answered = true;
    notifyListeners();
  }

  void clearTopic() {
    _currentTopic = null;
    _tasks = [];
    _currentIndex = 0;
    _lastCorrect = null;
    _answered = false;
    notifyListeners();
  }
}
