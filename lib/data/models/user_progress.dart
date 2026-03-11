/// Запись об ответе пользователя (для статистики)
class AnswerRecord {
  final String taskId;
  final String topicId;
  final bool isCorrect;
  final DateTime at;

  AnswerRecord({
    required this.taskId,
    required this.topicId,
    required this.isCorrect,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'taskId': taskId,
        'topicId': topicId,
        'isCorrect': isCorrect,
        'at': at.toIso8601String(),
      };

  static AnswerRecord fromJson(Map<String, dynamic> json) => AnswerRecord(
        taskId: (json['taskId'] ?? json['questionId']) as String,
        topicId: json['topicId'] as String,
        isCorrect: json['isCorrect'] as bool,
        at: DateTime.parse(json['at'] as String),
      );
}

/// Сводка по теме: сколько решено, сколько верно
class TopicStats {
  final String topicId;
  final int total;
  final int correct;

  TopicStats({required this.topicId, required this.total, required this.correct});

  double get successRate => total == 0 ? 0.0 : correct / total;
  bool get isWeak => total >= 3 && successRate < 0.6;
}
