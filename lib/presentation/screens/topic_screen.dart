import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/providers/progress_provider.dart';
import '../../domain/providers/task_provider.dart';
import 'task_screen.dart';

/// Список тем; по нажатию — переход к заданиям темы.
class TopicScreen extends StatelessWidget {
  const TopicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = TaskRepository();
    final topics = repo.getTopics();
    final progress = context.watch<ProgressProvider>();
    final topicStats = progress.getTopicStats();

    return Scaffold(
      appBar: AppBar(title: const Text('Темы и вопросы')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: topics.length,
        itemBuilder: (context, i) {
          final topic = topics[i];
          final ts = topicStats[topic.id];
          final isWeak = ts != null && ts.total >= 3 && ts.successRate < 0.6;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(topic.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(topic.shortDescription, style: Theme.of(context).textTheme.bodySmall),
                  if (ts != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          isWeak ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                          size: 16,
                          color: isWeak ? Theme.of(context).colorScheme.error : Colors.green,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Ответов: ${ts.total}, верно ${(ts.successRate * 100).round()}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                context.read<TaskProvider>().selectTopic(topic);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskScreen()));
              },
            ),
          );
        },
      ),
    );
  }
}
