/// Нормализация и сравнение введённого ответа с эталонным.
/// Учитывает запятую/точку, пробелы, регистр, несколько значений через ";".
/// Для чисел учитывает погрешность: "5.0" и "5" считаются верными.
bool isAnswerCorrect(String userInput, String correctAnswer) {
  final user = _normalize(userInput);
  final correct = _normalize(correctAnswer);

  if (user == correct) return true;

  // Сравнение с учётом числовой погрешности (5.0 == 5, 0.125 == 0,125)
  final userParts = user.split(';');
  final correctParts = correct.split(';');
  if (userParts.length != correctParts.length) return false;
  for (var i = 0; i < userParts.length; i++) {
    if (!_valuesMatch(userParts[i].trim(), correctParts[i].trim())) return false;
  }
  return true;
}

String _normalize(String s) {
  return s
      .trim()
      .toLowerCase()
      .replaceAll(',', '.')
      .replaceAll(' ', '')
      .replaceAll('х', 'x')
      .replaceAll('×', 'x');
}

/// Сравнивает два значения: точное совпадение или равенство как числа (с погрешностью).
bool _valuesMatch(String a, String b) {
  if (a == b) return true;
  final num? numA = _tryParseNumber(a);
  final num? numB = _tryParseNumber(b);
  if (numA != null && numB != null) {
    if (numA is int && numB is int) return numA == numB;
    const epsilon = 1e-9;
    return (numA - numB).abs() < epsilon;
  }
  return false;
}

/// Парсит только «чистые» числа (без букв и π), чтобы "5.0" и "5" считались равными.
num? _tryParseNumber(String s) {
  if (s.isEmpty) return null;
  // Не считаем числом строки с π или буквами — сравниваем как строки.
  if (s.contains('π') || s.contains(RegExp(r'[a-zа-я]'))) return null;
  return num.tryParse(s);
}
