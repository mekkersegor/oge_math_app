/// DTO для ответа API с заданиями ОГЭ.
class ApiTaskResponse {
  final int id;
  final String topic;
  final int taskNumber;
  final String questionText;
  final String correctAnswer;
  final String explanationUrl;
  final int difficulty;

  const ApiTaskResponse({
    required this.id,
    required this.topic,
    required this.taskNumber,
    required this.questionText,
    required this.correctAnswer,
    required this.explanationUrl,
    required this.difficulty,
  });

  factory ApiTaskResponse.fromJson(Map<String, dynamic> json) {
    return ApiTaskResponse(
      id: json['id'] as int,
      topic: json['topic'] as String,
      taskNumber: json['taskNumber'] as int,
      questionText: json['questionText'] as String,
      correctAnswer: json['correctAnswer'] as String,
      explanationUrl: (json['explanationUrl'] as String?) ?? '',
      difficulty: (json['difficulty'] as int?) ?? 1,
    );
  }
}

