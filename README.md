# ОГЭ Математика

Кроссплатформенное приложение для подготовки к ОГЭ по математике (9 класс) на **Flutter** — Android и iOS.

## Структура проекта

```
lib/
├── main.dart                    # Точка входа, провайдеры
├── core/                        # Общее для приложения
│   ├── constants/
│   │   └── app_colors.dart      # Цвета темы
│   ├── themes/
│   │   └── theme_data.dart      # Светлая и тёмная темы
│   └── utils/
│       └── math_parser.dart     # Проверка введённых ответов
├── data/                        # Данные
│   ├── models/
│   │   ├── task.dart            # Задание и тема
│   │   ├── user_progress.dart  # Прогресс и статистика
│   │   └── trap.dart           # Ловушка ОГЭ
│   └── repositories/
│       ├── task_repository.dart    # Темы, задания, ловушки
│       └── progress_repository.dart # Сохранение статистики
├── domain/                      # Бизнес-логика
│   ├── providers/
│   │   ├── task_provider.dart      # Текущее задание, навигация
│   │   └── progress_provider.dart  # Прогресс пользователя
│   └── services/
│       └── video_service.dart     # Заглушка для видео
└── presentation/               # UI
    ├── screens/
    │   ├── onboarding_screen.dart
    │   ├── home_screen.dart
    │   ├── topic_screen.dart
    │   ├── task_screen.dart
    │   ├── profile_screen.dart
    │   └── traps_screen.dart
    └── widgets/
        ├── custom_app_bar.dart
        ├── progress_indicator.dart
        └── error_tile.dart
```

## Возможности

- **Темы и задания** — короткие ответы по разделам ОГЭ.
- **Статистика** — ответы, процент успеха, слабые стороны (темы с &lt; 60% при ≥3 ответах).
- **Ловушки ОГЭ** — типичные ошибки и как их избежать.
- **Онбординг** — при первом запуске.

## Запуск

```bash
flutter pub get
flutter run
```

Сборка: `flutter build apk` / `flutter build ios`.
