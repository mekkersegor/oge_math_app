/// Задание ОГЭ по математике.
class Task {
  /// Уникальный идентификатор задания
  final int id;

  /// Идентификатор или название темы (раздела)
  final String topic;

  /// Номер задания внутри темы
  final int taskNumber;

  /// Текст вопроса (условие задания)
  final String questionText;

  /// Правильный краткий ответ
  final String correctAnswer;

  /// Ссылка на видеоразбор или текстовое объяснение
  final String explanationUrl;

  /// Сложность задания (например, 1 — легко, 2 — средне, 3 — сложно)
  final int difficulty;

  Task({
    required this.id,
    required this.topic,
    required this.taskNumber,
    required this.questionText,
    required this.correctAnswer,
    required this.explanationUrl,
    required this.difficulty,
  });

  /// Создание задания из JSON (например, из API или локальной БД).
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      topic: json['topic'] as String,
      taskNumber: json['taskNumber'] as int,
      questionText: json['questionText'] as String,
      correctAnswer: json['correctAnswer'] as String,
      explanationUrl: (json['explanationUrl'] as String?) ?? '',
      difficulty: (json['difficulty'] as int?) ?? 1,
    );
  }

  /// Для совместимости с кодом, использующим topicId.
  String get topicId => topic;

  /// Для совместимости с кодом, использующим text.
  String get text => questionText;

  /// Подсказка: если есть explanationUrl, возвращаем его, иначе null.
  String? get hint => explanationUrl.isEmpty ? null : explanationUrl;

  /// Строковый идентификатор для сохранения в прогресс (например, в SharedPreferences).
  String get stringId => id.toString();
}

/// Тема (раздел) курса ОГЭ
class Topic {
  final String id;
  final String title;
  final String shortDescription;

  const Topic({
    required this.id,
    required this.title,
    required this.shortDescription,
  });
}
