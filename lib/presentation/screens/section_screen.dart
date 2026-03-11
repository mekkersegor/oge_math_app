import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/providers/progress_provider.dart';
import '../../domain/providers/task_provider.dart';
import 'task_screen.dart';

/// Данные раздела для главного экрана и Hero.
class SectionData {
  const SectionData({
    required this.id,
    required this.title,
    required this.icon,
    required this.topicIds,
    required this.color,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<String> topicIds;
  final Color color;
}

const List<SectionData> kSections = [
  SectionData(
    id: 'algebra',
    title: 'Алгебра',
    icon: Icons.functions_rounded,
    topicIds: ['algebra_numbers', 'algebra_equations', 'algebra_functions'],
    color: AppColors.primary,
  ),
  SectionData(
    id: 'geometry',
    title: 'Геометрия',
    icon: Icons.square_foot_rounded,
    topicIds: ['geometry'],
    color: Color(0xFF00897B),
  ),
  SectionData(
    id: 'real',
    title: 'Реальные задачи',
    icon: Icons.analytics_outlined,
    topicIds: ['real_math'],
    color: Color(0xFF7B1FA2),
  ),
  SectionData(
    id: 'traps',
    title: 'Ловушки ОГЭ',
    icon: Icons.lightbulb_outline_rounded,
    topicIds: [],
    color: Color(0xFFE65100),
  ),
];

/// Экран раздела: список тем (заданий) по выбранному разделу.
class SectionScreen extends StatelessWidget {
  const SectionScreen({super.key, required this.section});

  final SectionData section;

  @override
  Widget build(BuildContext context) {
    final repo = TaskRepository();
    final topics = section.topicIds
        .map((id) => repo.getTopicById(id))
        .whereType<Topic>()
        .toList();
    final progress = context.watch<ProgressProvider>();
    final topicStats = progress.getTopicStats();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 56,
            pinned: true,
            floating: false,
            title: Hero(
              tag: 'section_${section.id}',
              child: Material(
                color: Colors.transparent,
                child: Text(
                  section.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            backgroundColor: section.color,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Text(
                'Выберите тему',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final topic = topics[i];
                final ts = topicStats[topic.id];
                final isWeak = ts != null && ts.total >= 3 && ts.successRate < 0.6;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: section.color.withOpacity(0.2),
                      child: Icon(section.icon, color: section.color),
                    ),
                    title: Text(topic.title),
                    subtitle: Text(topic.shortDescription, style: Theme.of(context).textTheme.bodySmall),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (ts != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(
                              isWeak ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                              size: 20,
                              color: isWeak ? Theme.of(context).colorScheme.error : Colors.green,
                            ),
                          ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () {
                      context.read<TaskProvider>().selectTopic(topic);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const TaskScreen()),
                      );
                    },
                  ),
                );
              },
              childCount: topics.length,
            ),
          ),
        ],
      ),
    );
  }
}
