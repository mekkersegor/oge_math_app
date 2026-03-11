import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/themes/app_theme.dart';
import 'data/database/task_database.dart';
import 'data/repositories/progress_repository.dart';
import 'data/repositories/task_repository.dart';
import 'domain/providers/progress_provider.dart';
import 'domain/providers/task_provider.dart';
import 'domain/providers/theme_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progressRepo = ProgressRepository();
  await progressRepo.load();
  TaskDao? taskDao;
  try {
    final db = await initTaskDatabase();
    taskDao = db.taskDao;
  } catch (_) {
    taskDao = null;
  }
  final taskRepo = TaskRepository(taskDao: taskDao);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressProvider(progressRepo)),
        ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo)),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const OgeMathApp(),
    ),
  );
}

class OgeMathApp extends StatelessWidget {
  const OgeMathApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;
    return MaterialApp(
      title: 'MathOGE: Твой личный тренер',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const _InitialScreen(),
    );
  }
}


class _InitialScreen extends StatefulWidget {
  const _InitialScreen();

  @override
  State<_InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<_InitialScreen> {
  bool _loading = true;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final progressProvider = context.read<ProgressProvider>();
    final taskProvider = context.read<TaskProvider>();

    final show = !await progressProvider.hasSeenOnboarding();
    // При первом запуске сразу загружаем все задания (API/БД/JSON) в репозиторий/Floor.
    await taskProvider.loadTasks();
    if (mounted) {
      setState(() {
        _loading = false;
        _showOnboarding = show;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _showOnboarding ? const OnboardingScreen() : const HomeScreen();
  }
}
