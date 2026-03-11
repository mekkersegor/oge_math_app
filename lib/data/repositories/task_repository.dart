import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../database/task_database.dart';
import '../models/task.dart';
import '../models/trap.dart';
import '../services/fipi_api_service.dart';

/// Репозиторий заданий: отдаёт данные из [TaskDao] (БД) и при необходимости из памяти.
class TaskRepository {
  final TaskDao? _taskDao;
  final FipiApiService _apiService;
  List<Topic> _topics = [];
  List<Task> _tasks = [];
  List<Trap> _traps = [];

  /// [taskDao] — опционально; если передан, [getTasks] и [getTaskById] берут данные из БД.
  /// [apiService] — источник заданий (имитация API ФИПИ).
  TaskRepository({
    TaskDao? taskDao,
    FipiApiService? apiService,
  })  : _taskDao = taskDao,
        _apiService = apiService ?? const FipiApiService() {
    _loadContent();
  }

  void _loadContent() {
    _topics = _buildTopics();
    _tasks = _buildTasks();
    _traps = _buildTraps();
  }

  /// Проверка наличия базы данных (DAO инициализирован).
  bool get hasDatabase => _taskDao != null;

  /// Основной гибридный метод получения заданий.
  ///
  /// 1. Сначала пробуем загрузить задания из источника (API или assets/oge_tasks.json).
  ///    - При успехе обновляем кэш в БД и возвращаем их.
  /// 2. Если источник пуст/ошибка — грузим из локальной БД.
  /// 3. Если БД пуста — загружаем из assets/oge_tasks.json и сохраняем в БД.
  Future<List<Task>> getTasksWithFallback() async {
    // 1. Всегда пробуем загрузить из «API» (сейчас это assets/oge_tasks.json — не требует сети).
    try {
      final apiTasks = await _apiService.fetchTasksFromApi();
      if (apiTasks.isNotEmpty) {
        final dao = _taskDao;
        if (dao != null) {
          await dao.insertTasks(_tasksToEntities(apiTasks));
        }
        return apiTasks;
      }
    } catch (e) {
      // ignore: avoid_print
      print('API error: $e');
    }

    // 2. Источник пуст или ошибка — грузим из БД.
    List<Task> localTasks = [];
    final dao = _taskDao;
    if (dao != null) {
      try {
        final entities = await dao.getAllTasks();
        localTasks = entities.map(_taskFromEntity).toList();
      } catch (_) {
        localTasks = [];
      }
    }

    // 3. Если БД пуста (первый запуск или ошибка) — подстраховываемся JSON-данными.
    if (localTasks.isEmpty) {
      final fallbackTasks = await _loadFallbackTasksFromJson();
      if (fallbackTasks.isNotEmpty) {
        if (dao != null) {
          await dao.insertTasks(_tasksToEntities(fallbackTasks));
        }
        return fallbackTasks;
      }

      // Совсем крайний случай: используем зашитые в код задания.
      if (_tasks.isNotEmpty) {
        return List<Task>.from(_tasks);
      }
    }

    return localTasks;
  }

  /// Все задания из БД. При отсутствии БД или ошибке возвращает пустой список.
  Future<List<Task>> getTasks() async {
    final dao = _taskDao;
    if (dao == null) return [];
    try {
      final entities = await dao.getAllTasks();
      return entities.map(_taskFromEntity).toList();
    } catch (_) {
      return [];
    }
  }

  /// Задание по id из БД. При отсутствии БД или ошибке возвращает null.
  Future<Task?> getTaskById(int id) async {
    final dao = _taskDao;
    if (dao == null) return null;
    try {
      final entity = await dao.getTaskById(id);
      return entity != null ? _taskFromEntity(entity) : null;
    } catch (_) {
      return null;
    }
  }

  static Task _taskFromEntity(TaskEntity e) => Task(
        id: e.id,
        topic: e.topic,
        taskNumber: e.taskNumber,
        questionText: e.questionText,
        correctAnswer: e.correctAnswer,
        explanationUrl: e.explanationUrl,
        difficulty: e.difficulty,
      );

  static List<TaskEntity> _tasksToEntities(List<Task> tasks) {
    return tasks
        .map(
          (t) => TaskEntity(
            id: t.id,
            topic: t.topic,
            taskNumber: t.taskNumber,
            questionText: t.questionText,
            correctAnswer: t.correctAnswer,
            explanationUrl: t.explanationUrl,
            difficulty: t.difficulty,
          ),
        )
        .toList();
  }

  /// Простейшая проверка наличия интернета.
  Future<bool> _checkInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Загрузка fallback-заданий из локального JSON в assets.
  Future<List<Task>> _loadFallbackTasksFromJson() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/oge_tasks.json');
      final List<dynamic> data = json.decode(jsonStr) as List<dynamic>;
      return data
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<Topic> getTopics() => List.unmodifiable(_topics);

  List<Task> getTasksForTopic(String topicId) =>
      _tasks.where((t) => t.topicId == topicId).toList();

  List<Trap> getTraps() => List.unmodifiable(_traps);

  Topic? getTopicById(String id) {
    try {
      return _topics.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Topic> _buildTopics() => [
        const Topic(
          id: 'algebra_numbers',
          title: 'Числа и вычисления',
          shortDescription: 'Натуральные числа, дроби, проценты, степени.',
        ),
        const Topic(
          id: 'algebra_equations',
          title: 'Уравнения и неравенства',
          shortDescription: 'Линейные уравнения, квадратные, системы.',
        ),
        const Topic(
          id: 'algebra_functions',
          title: 'Функции и графики',
          shortDescription: 'Линейная, квадратичная функции, чтение графиков.',
        ),
        const Topic(
          id: 'geometry',
          title: 'Геометрия',
          shortDescription: 'Треугольники, окружность, площади, углы.',
        ),
        const Topic(
          id: 'real_math',
          title: 'Реальная математика',
          shortDescription: 'Задачи на проценты, таблицы, графики из жизни.',
        ),
      ];

  List<Task> _buildTasks() => [
        Task(id: 1, topic: 'algebra_numbers', taskNumber: 1, questionText: 'Вычислите: 0,24 · 10³', correctAnswer: '240', explanationUrl: '0,24 · 1000 = ?', difficulty: 1),
        Task(id: 2, topic: 'algebra_numbers', taskNumber: 2, questionText: 'Сколько процентов составляет число 18 от 90?', correctAnswer: '20', explanationUrl: '18/90 · 100', difficulty: 1),
        Task(id: 3, topic: 'algebra_numbers', taskNumber: 3, questionText: 'Вычислите: 2⁻³', correctAnswer: '0,125', explanationUrl: '1/2³ = 1/8', difficulty: 1),
        Task(id: 4, topic: 'algebra_numbers', taskNumber: 4, questionText: 'Округлите 3,785 до десятых.', correctAnswer: '3,8', explanationUrl: 'Цифра 8 ≥ 5 → округляем вверх.', difficulty: 1),
        Task(id: 5, topic: 'algebra_numbers', taskNumber: 5, questionText: 'Найдите 15% от 80.', correctAnswer: '12', explanationUrl: '80 · 0,15', difficulty: 1),
        Task(id: 6, topic: 'algebra_equations', taskNumber: 1, questionText: 'Решите уравнение: 3x − 7 = 2x + 5', correctAnswer: '12', explanationUrl: 'Перенесите 2x влево, 7 вправо.', difficulty: 1),
        Task(id: 7, topic: 'algebra_equations', taskNumber: 2, questionText: 'Решите уравнение: x² − 9 = 0', correctAnswer: '3;-3', explanationUrl: 'Разность квадратов: (x−3)(x+3)=0. В ответ записать оба корня через ;', difficulty: 2),
        Task(id: 8, topic: 'algebra_equations', taskNumber: 3, questionText: 'При каком x значение 2x − 4 равно 10?', correctAnswer: '7', explanationUrl: '2x − 4 = 10', difficulty: 1),
        Task(id: 9, topic: 'algebra_equations', taskNumber: 4, questionText: 'Решите неравенство: 5 − 2x > 1', correctAnswer: 'x<2', explanationUrl: '−2x > −4, делим на −2, знак меняется.', difficulty: 2),
        Task(id: 10, topic: 'algebra_equations', taskNumber: 5, questionText: 'Сумма двух чисел 20, разность 4. Меньшее число?', correctAnswer: '8', explanationUrl: 'Система: a+b=20, a−b=4. Выразите a и b.', difficulty: 2),
        Task(id: 11, topic: 'algebra_functions', taskNumber: 1, questionText: 'Угловой коэффициент прямой y = −4x + 1 равен …', correctAnswer: '-4', explanationUrl: 'k в уравнении y = kx + b', difficulty: 1),
        Task(id: 12, topic: 'algebra_functions', taskNumber: 2, questionText: 'Ветви параболы y = x² − 5 направлены … (вверх/вниз)', correctAnswer: 'вверх', explanationUrl: 'Коэффициент при x² положительный.', difficulty: 1),
        Task(id: 13, topic: 'algebra_functions', taskNumber: 3, questionText: 'График y = 2x проходит через точку (0; …)', correctAnswer: '1', explanationUrl: 'При x=0: y = 2⁰', difficulty: 1),
        Task(id: 14, topic: 'algebra_functions', taskNumber: 4, questionText: 'Нули функции y = x² − 4 — это x = … (оба через ;)', correctAnswer: '-2;2', explanationUrl: 'x² = 4', difficulty: 1),
        Task(id: 15, topic: 'algebra_functions', taskNumber: 5, questionText: 'Прямая y = kx + 3 проходит через (1; 5). Найдите k.', correctAnswer: '2', explanationUrl: '5 = k·1 + 3', difficulty: 1),
        Task(id: 16, topic: 'geometry', taskNumber: 1, questionText: 'Сумма углов треугольника в градусах?', correctAnswer: '180', explanationUrl: '', difficulty: 1),
        Task(id: 17, topic: 'geometry', taskNumber: 2, questionText: 'В прямоугольном треугольнике катеты 3 и 4. Гипотенуза?', correctAnswer: '5', explanationUrl: 'Теорема Пифагора.', difficulty: 1),
        Task(id: 18, topic: 'geometry', taskNumber: 3, questionText: 'Центральный угол 90°. Длина дуги (доля от длины окружности)? Запишите дробь, например 1/4', correctAnswer: '1/4', explanationUrl: '90°/360°', difficulty: 2),
        Task(id: 19, topic: 'geometry', taskNumber: 4, questionText: 'Площадь круга S = πr². При r = 5 чему равно S? (ответ число, π оставить)', correctAnswer: '25π', explanationUrl: 'r² = 25', difficulty: 1),
        Task(id: 20, topic: 'geometry', taskNumber: 5, questionText: 'Внешний угол при вершине треугольника 120°. Внутренний угол там же?', correctAnswer: '60', explanationUrl: 'Внутренний + внешний = 180°', difficulty: 1),
        Task(id: 21, topic: 'real_math', taskNumber: 1, questionText: 'Цена выросла на 20%, затем ещё на 10%. На сколько % выросла относительно начальной? (округлить целое)', correctAnswer: '32', explanationUrl: '1,2 · 1,1 = 1,32 → +32%', difficulty: 2),
        Task(id: 22, topic: 'real_math', taskNumber: 2, questionText: '5 рабочих за 6 дней делают работу. За сколько дней 10 рабочих?', correctAnswer: '3', explanationUrl: 'Обратная пропорциональность.', difficulty: 2),
        Task(id: 23, topic: 'real_math', taskNumber: 3, questionText: 'Скидка 15%. Цена была 800 ₽. Цена со скидкой?', correctAnswer: '680', explanationUrl: '800 · 0,85', difficulty: 1),
        Task(id: 24, topic: 'real_math', taskNumber: 4, questionText: 'Среднее арифметическое чисел 2, 4, 6, 8?', correctAnswer: '5', explanationUrl: '(2+4+6+8)/4', difficulty: 1),
        Task(id: 25, topic: 'real_math', taskNumber: 5, questionText: 'В таблице частот: значение 5 встретилось 3 раза, 7 — 2 раза. Среднее?', correctAnswer: '5,8', explanationUrl: '(5·3 + 7·2) / 5', difficulty: 2),
      ];

  List<Trap> _buildTraps() => [
        const Trap(id: 't1', title: 'Знак при делении на отрицательное', mistake: 'В неравенстве −2x > 6 делят на −2 и оставляют знак >, получая x > −3.', howToAvoid: 'При делении или умножении неравенства на отрицательное число знак неравенства обязательно меняется: < ↔ >, ≤ ↔ ≥. Правильно: x < −3.', example: '−2x > 6 ⇒ x < −3', topicId: 'algebra_equations'),
        const Trap(id: 't2', title: 'Потеря корня в уравнении x² = a', mistake: 'Пишут только x = √a и забывают x = −√a.', howToAvoid: 'Уравнение x² = a при a > 0 имеет два корня: x = √a и x = −√a. При a = 0 один корень 0.', example: 'x² = 9 ⇒ x = 3 или x = −3', topicId: 'algebra_equations'),
        const Trap(id: 't3', title: 'Ошибка в порядке действий', mistake: 'Считают 2 + 3·4 как (2+3)·4 = 20 вместо 2 + 12 = 14.', howToAvoid: 'Сначала умножение и деление, потом сложение и вычитание. Степени и скобки — в первую очередь.', example: '2 + 3·4 = 2 + 12 = 14', topicId: 'algebra_numbers'),
        const Trap(id: 't4', title: 'Проценты от процентов', mistake: '«Сначала +20%, потом +10% — значит всего +30%».', howToAvoid: 'Проценты от нового значения не складываются. Умножайте на множители: 1,2 · 1,1 = 1,32, то есть +32%.', example: '100 → +20% → 120 → +10% от 120 → 132. Итого +32%.', topicId: 'real_math'),
        const Trap(id: 't5', title: 'Гипотенуза и катет', mistake: 'Путают, где гипотенуза, и применяют не ту формулу или подставляют не те стороны.', howToAvoid: 'Гипотенуза — сторона напротив прямого угла, самая длинная. a² + b² = c², где c — гипотенуза.', example: 'Катеты 3 и 4 ⇒ c = √(9+16) = 5', topicId: 'geometry'),
        const Trap(id: 't6', title: 'Округление до заданного разряда', mistake: 'Округляют не тот разряд или неправильно смотрят на следующую цифру.', howToAvoid: 'Смотрите на цифру сразу справа от нужного разряда. Если 5, 6, 7, 8, 9 — округляем вверх; 0–4 — оставляем.', example: '3,785 до десятых: десятые — 7, дальше 8 ≥ 5 ⇒ 3,8', topicId: 'algebra_numbers'),
        const Trap(id: 't7', title: 'Запись краткого ответа в бланк', mistake: 'Пишут «x = 5» вместо «5» или записывают единицы измерения, когда не просят.', howToAvoid: 'В бланке кратких ответов — только число (или числа через ;). Без «x =», без единиц, без лишних слов.', example: 'Ответ: 5', topicId: null),
        const Trap(id: 't8', title: 'Пропуск второго корня в квадратном уравнении', mistake: 'Решают x² − 5x = 0 вынесением x: x(x−5)=0, но в ответ пишут только 5.', howToAvoid: 'Произведение равно нулю, когда хотя бы один множитель нуль: x = 0 или x = 5. Оба корня в ответ.', example: 'x² − 5x = 0 ⇒ x = 0; 5', topicId: 'algebra_equations'),
      ];
}
