import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/providers/progress_provider.dart';
import '../../domain/providers/task_provider.dart';
import '../../domain/providers/theme_provider.dart';
import '../widgets/progress_indicator.dart';
import 'profile_screen.dart';
import 'section_screen.dart';
import 'traps_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final tasksCount = context.watch<TaskProvider>().tasks.length;
    final weak = progress.getWeakTopics();
    final topicTitles = {
      'algebra_numbers': 'Числа и вычисления',
      'algebra_equations': 'Уравнения и неравенства',
      'algebra_functions': 'Функции и графики',
      'geometry': 'Геометрия',
      'real_math': 'Реальная математика',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('MathOGE'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : themeProvider.themeMode == ThemeMode.light
                      ? Icons.dark_mode_rounded
                      : Icons.brightness_auto_rounded,
            ),
            tooltip: 'Переключить тему',
            onPressed: () => themeProvider.cycleTheme(),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ProgressIndicatorWidget(
                        value: progress.totalAnswered == 0 ? 0.0 : progress.overallSuccessRate,
                        label: progress.totalAnswered == 0 ? '—' : '${(progress.overallSuccessRate * 100).round()}%',
                      ),
                      Column(
                        children: [
                          Text('${progress.totalAnswered}', style: Theme.of(context).textTheme.headlineSmall),
                          Text('ответов', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      Column(
                        children: [
                          Text('${progress.totalCorrect}', style: Theme.of(context).textTheme.headlineSmall),
                          Text('верно', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                  if (weak.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Слабые стороны',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                    ),
                    const SizedBox(height: 4),
                    ...weak.take(3).map((s) {
                      final title = topicTitles[s.topicId] ?? s.topicId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 18, color: Theme.of(context).colorScheme.error),
                            const SizedBox(width: 8),
                            Expanded(child: Text('$title — ${(s.successRate * 100).round()}%')),
                          ],
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 16),
                  if (tasksCount > 0)
                    Text(
                      'База заданий: $tasksCount задач',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Разделы',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final section = kSections[index];
                  return Hero(
                    tag: 'section_${section.id}',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (section.id == 'traps') {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const TrapsScreen()),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SectionScreen(section: section),
                              ),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: section.color.withOpacity(0.2),
                                  child: Icon(section.icon, size: 32, color: section.color),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  section.title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                childCount: kSections.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
                icon: const Icon(Icons.person_rounded),
                label: const Text('Профиль и статистика'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
