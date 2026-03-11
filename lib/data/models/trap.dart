/// Ловушка ОГЭ — типичная ошибка девятиклассников
class Trap {
  final String id;
  final String title;
  final String mistake;
  final String howToAvoid;
  final String? example;
  final String? topicId;

  const Trap({
    required this.id,
    required this.title,
    required this.mistake,
    required this.howToAvoid,
    this.example,
    this.topicId,
  });
}
