import 'package:flutter_test/flutter_test.dart';
import 'package:oge_math_app/data/models/task.dart';
import 'package:oge_math_app/data/repositories/task_repository.dart';

void main() {
  group('TaskRepository (без DAO)', () {
    late TaskRepository repo;

    setUp(() {
      repo = TaskRepository();
    });

    test('hasDatabase возвращает false при создании без DAO', () {
      expect(repo.hasDatabase, isFalse);
    });

    test('getTopics возвращает 5 тем', () {
      final topics = repo.getTopics();
      expect(topics.length, 5);
      expect(topics.map((t) => t.id), contains('algebra_numbers'));
      expect(topics.map((t) => t.id), contains('geometry'));
      expect(topics.map((t) => t.id), contains('real_math'));
    });

    test('getTopicById возвращает тему по id', () {
      final topic = repo.getTopicById('algebra_numbers');
      expect(topic, isNotNull);
      expect(topic!.title, 'Числа и вычисления');
    });

    test('getTopicById возвращает null для несуществующего id', () {
      expect(repo.getTopicById('invalid_id'), isNull);
    });

    test('getTasksForTopic возвращает задания по теме', () {
      final tasks = repo.getTasksForTopic('algebra_numbers');
      expect(tasks.length, 5);
      expect(tasks.every((t) => t.topicId == 'algebra_numbers'), isTrue);
    });

    test('getTasksForTopic возвращает пустой список для неизвестной темы', () {
      final tasks = repo.getTasksForTopic('unknown');
      expect(tasks, isEmpty);
    });

    test('getTraps возвращает список ловушек', () {
      final traps = repo.getTraps();
      expect(traps.length, 8);
    });

    test('getTasks без DAO возвращает пустой список', () async {
      final tasks = await repo.getTasks();
      expect(tasks, isEmpty);
    });

    test('getTaskById без DAO возвращает null', () async {
      final task = await repo.getTaskById(1);
      expect(task, isNull);
    });

    test('задания в памяти имеют корректные поля', () {
      final tasks = repo.getTasksForTopic('algebra_numbers');
      expect(tasks.isNotEmpty, isTrue);
      final first = tasks.first;
      expect(first.id, isPositive);
      expect(first.questionText, isNotEmpty);
      expect(first.correctAnswer, isNotEmpty);
      expect(first.topicId, 'algebra_numbers');
    });
  });
}
