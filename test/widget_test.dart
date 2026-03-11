import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:oge_math_app/main.dart';
import 'package:oge_math_app/data/repositories/progress_repository.dart';
import 'package:oge_math_app/data/repositories/task_repository.dart';
import 'package:oge_math_app/domain/providers/progress_provider.dart';
import 'package:oge_math_app/domain/providers/task_provider.dart';

void main() {
  testWidgets('App starts and shows main screen', (WidgetTester tester) async {
    final progressRepo = ProgressRepository();
    await progressRepo.load();
    await progressRepo.setOnboardingSeen();
    final taskRepo = TaskRepository();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressProvider(progressRepo)),
          ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo)),
        ],
        child: const OgeMathApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ОГЭ Математика'), findsOneWidget);
    expect(find.text('Темы и вопросы'), findsOneWidget);
  });
}
