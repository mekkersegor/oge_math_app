import 'dart:async';
import 'dart:io';
import 'package:floor/floor.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;

part 'task_database.g.dart';

/// Сущность задания для хранения в SQLite (копия модели [Task]).
@entity
class TaskEntity {
  /// Уникальный идентификатор задания (первичный ключ).
  @primaryKey
  final int id;

  /// Идентификатор или название темы (раздела).
  final String topic;

  /// Номер задания внутри темы.
  final int taskNumber;

  /// Текст вопроса (условие задания).
  final String questionText;

  /// Правильный краткий ответ.
  final String correctAnswer;

  /// Ссылка на видеоразбор или текстовое объяснение.
  final String explanationUrl;

  /// Сложность задания (1 — легко, 2 — средне, 3 — сложно).
  final int difficulty;

  TaskEntity({
    required this.id,
    required this.topic,
    required this.taskNumber,
    required this.questionText,
    required this.correctAnswer,
    required this.explanationUrl,
    required this.difficulty,
  });
}

/// DAO для работы с таблицей заданий.
@dao
abstract class TaskDao {
  /// Все задания.
  @Query('SELECT * FROM TaskEntity')
  Future<List<TaskEntity>> getAllTasks();

  /// Задания по теме.
  @Query('SELECT * FROM TaskEntity WHERE topic = :topic ORDER BY taskNumber')
  Future<List<TaskEntity>> getTasksByTopic(String topic);

  /// Задание по id.
  @Query('SELECT * FROM TaskEntity WHERE id = :id')
  Future<TaskEntity?> getTaskById(int id);

  /// Вставка списка заданий.
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertTasks(List<TaskEntity> tasks);
}

@Database(version: 1, entities: [TaskEntity])
abstract class TaskDatabase extends FloorDatabase {
  TaskDao get taskDao;
}

/// Путь к файлу БД в assets (копируется при первом запуске).
const String _kDbAssetPath = 'assets/database/oge_math.db';

/// Имя файла БД в хранилище приложения.
const String _kDbFileName = 'oge_math.db';

/// Инициализация БД: копирование из assets при первом запуске, затем открытие.
Future<TaskDatabase> initTaskDatabase() async {
  final dbDir = await sqflite.getDatabasesPath();
  final dbPath = p.join(dbDir, _kDbFileName);
  final file = File(dbPath);

  // При первом запуске копируем БД из assets, если файл ещё не существует.
  if (!file.existsSync()) {
    try {
      final data = await rootBundle.load(_kDbAssetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await file.writeAsBytes(bytes);
    } catch (_) {
      // Файла в assets нет — при build() будет создана пустая БД.
    }
  }

  // Builder принимает имя файла; sqflite положит его в getDatabasesPath().
  return $FloorTaskDatabase.databaseBuilder(_kDbFileName).build();
}
