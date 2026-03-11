import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oge_math_app/data/repositories/progress_repository.dart';
import 'package:oge_math_app/data/repositories/task_repository.dart';
import 'package:oge_math_app/domain/providers/progress_provider.dart';
import 'package:oge_math_app/domain/providers/task_provider.dart';
import 'package:oge_math_app/domain/providers/theme_provider.dart';
import 'package:oge_math_app/presentation/screens/home_screen.dart';
import 'package:oge_math_app/presentation/screens/profile_screen.dart';
import 'package:oge_math_app/presentation/screens/section_screen.dart';

void main() {
  late ProgressRepository progressRepo;
  late TaskRepository taskRepo;

  setUpAll(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUp(() {
    progressRepo = ProgressRepository();
    taskRepo = TaskRepository();
  });

  Widget wrapWithProviders(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressProvider(progressRepo)),
        ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo)),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  testWidgets('HomeScreen отображает заголовок и кнопку переключения темы', (WidgetTester tester) async {
    await progressRepo.load();
    await progressRepo.setOnboardingSeen();

    await tester.pumpWidget(wrapWithProviders(const HomeScreen()));
    await tester.pump();

    expect(find.text('ОГЭ Математика'), findsOneWidget);
    expect(find.byIcon(Icons.brightness_auto_rounded), findsOneWidget);
  });

  testWidgets('HomeScreen отображает блок статистики и разделы', (WidgetTester tester) async {
    await progressRepo.load();
    await progressRepo.setOnboardingSeen();

    await tester.pumpWidget(wrapWithProviders(const HomeScreen()));
    await tester.pump();

    expect(find.text('ответов'), findsOneWidget);
    expect(find.text('верно'), findsOneWidget);
    expect(find.text('Разделы'), findsOneWidget);
    expect(find.text('Алгебра'), findsOneWidget);
    expect(find.text('Геометрия'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Реальные задачи'), 50);
    expect(find.text('Реальные задачи'), findsOneWidget);
  });

  testWidgets('На экране есть кнопка Профиль и статистика', (WidgetTester tester) async {
    await progressRepo.load();
    await progressRepo.setOnboardingSeen();

    await tester.pumpWidget(wrapWithProviders(const HomeScreen()));
    await tester.pump();

    await tester.scrollUntilVisible(find.text('Профиль и статистика'), 50);
    expect(find.text('Профиль и статистика'), findsOneWidget);
  });

  testWidgets('Навигация: карточка раздела открывает SectionScreen', (WidgetTester tester) async {
    await progressRepo.load();
    await progressRepo.setOnboardingSeen();

    await tester.pumpWidget(wrapWithProviders(const HomeScreen()));
    await tester.pump();

    await tester.tap(find.text('Алгебра').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SectionScreen), findsOneWidget);
  });

  testWidgets('Переключение темы меняет иконку в AppBar', (WidgetTester tester) async {
    await progressRepo.load();
    await progressRepo.setOnboardingSeen();

    await tester.pumpWidget(wrapWithProviders(const HomeScreen()));
    await tester.pump();

    expect(find.byIcon(Icons.brightness_auto_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.brightness_auto_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
  });
}
