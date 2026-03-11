import 'package:flutter_test/flutter_test.dart';
import 'package:oge_math_app/data/models/task.dart';
import 'package:oge_math_app/data/repositories/task_repository.dart';
import 'package:oge_math_app/domain/providers/task_provider.dart';

void main() {
  group('TaskProvider', () {
    late TaskRepository repo;
    late TaskProvider provider;

    setUp(() {
      repo = TaskRepository();
      provider = TaskProvider(repo);
    });

    test('после loadTasks темы и задания загружены из памяти', () async {
      await provider.loadTasks();
      expect(provider.topics.length, 5);
      expect(provider.tasks.length, greaterThanOrEqualTo(5));
    });

    test('selectTopic подставляет задания по теме', () {
      final topics = repo.getTopics();
      expect(topics.isNotEmpty, isTrue);
      final algebra = topics.firstWhere((t) => t.id == 'algebra_numbers');

      provider.selectTopic(algebra);

      expect(provider.currentTopic?.id, 'algebra_numbers');
      expect(provider.tasks.length, 5);
      expect(provider.currentIndex, 0);
      expect(provider.answered, isFalse);
    });

    test('checkAnswer возвращает true для верного ответа', () {
      provider.selectTopic(repo.getTopics().firstWhere((t) => t.id == 'algebra_numbers'));
      final task = provider.currentTask!;
      final result = provider.checkAnswer(task.correctAnswer);
      expect(result, isTrue);
      expect(provider.lastCorrect, isTrue);
      expect(provider.answered, isTrue);
    });

    test('checkAnswer возвращает false для неверного ответа', () {
      provider.selectTopic(repo.getTopics().firstWhere((t) => t.id == 'algebra_numbers'));
      provider.checkAnswer('неправильно');
      expect(provider.lastCorrect, isFalse);
      expect(provider.answered, isTrue);
    });

    test('checkAnswer учитывает погрешность (240.0 и 240)', () {
      provider.selectTopic(repo.getTopics().firstWhere((t) => t.id == 'algebra_numbers'));
      // Первое задание в теме — правильный ответ "240"
      expect(provider.checkAnswer('240'), isTrue);
      provider.selectTopic(repo.getTopics().firstWhere((t) => t.id == 'algebra_numbers'));
      expect(provider.checkAnswer('240.0'), isTrue);
    });

    test('nextTask переключает на следующее задание', () {
      provider.selectTopic(repo.getTopics().firstWhere((t) => t.id == 'algebra_numbers'));
      final firstTask = provider.currentTask;
      provider.nextTask();
      expect(provider.currentTask, isNot(equals(firstTask)));
      expect(provider.answered, isFalse);
    });

    test('loadSimilarTask подставляет другую задачу из той же темы', () {
      provider.selectTopic(repo.getTopics().firstWhere((t) => t.id == 'algebra_numbers'));
      final initialTask = provider.currentTask!;
      provider.loadSimilarTask();
      expect(provider.currentTask?.topicId, initialTask.topicId);
      expect(provider.answered, isFalse);
    });

    test('clearTopic сбрасывает состояние', () {
      provider.selectTopic(repo.getTopics().first);
      provider.checkAnswer('1');
      provider.clearTopic();
      expect(provider.currentTopic, isNull);
      expect(provider.tasks, isEmpty);
      expect(provider.answered, isFalse);
    });
  });
}
