import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/api_task_response.dart';
import '../models/task.dart';

/// Сервис, отвечающий за загрузку заданий из внешнего источника (ФИПИ или аналог).
/// Пока официального API нет, имитируем его, читая JSON из assets.
class FipiApiService {
  const FipiApiService();

  /// Имитация запроса к API ФИПИ.
  ///
  /// Сейчас: читает `assets/oge_tasks.json`, парсит и возвращает список [Task].
  /// Добавлен таймаут и обработка ошибок — при любой проблеме возвращается пустой список.
  Future<List<Task>> fetchTasksFromApi() async {
    try {
      // Имитируем сетевую задержку.
      await Future.delayed(const Duration(milliseconds: 300));

      final jsonStr = await rootBundle
          .loadString('assets/oge_tasks.json')
          .timeout(const Duration(seconds: 5));

      final data = jsonDecode(jsonStr) as List<dynamic>;
      return data
          .map((e) => ApiTaskResponse.fromJson(e as Map<String, dynamic>))
          .map(
            (dto) => Task(
              id: dto.id,
              topic: dto.topic,
              taskNumber: dto.taskNumber,
              questionText: dto.questionText,
              correctAnswer: dto.correctAnswer,
              explanationUrl: dto.explanationUrl,
              difficulty: dto.difficulty,
            ),
          )
          .toList();
    } on TimeoutException catch (_) {
      // Таймаут — ведём себя так, как будто API недоступен.
      return [];
    } catch (_) {
      // Любая другая ошибка парсинга/чтения.
      return [];
    }
  }

  /// Локальная подстраховка: загрузка тех же заданий из assets без имитации сети.
  Future<List<Task>> loadFallbackTasksFromAssets() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/oge_tasks.json');
      final data = jsonDecode(jsonStr) as List<dynamic>;
      return data
          .map((e) => ApiTaskResponse.fromJson(e as Map<String, dynamic>))
          .map(
            (dto) => Task(
              id: dto.id,
              topic: dto.topic,
              taskNumber: dto.taskNumber,
              questionText: dto.questionText,
              correctAnswer: dto.correctAnswer,
              explanationUrl: dto.explanationUrl,
              difficulty: dto.difficulty,
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }
}

