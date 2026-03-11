import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/providers/progress_provider.dart';

/// Экран списка ловушек ОГЭ (типичные ошибки и как избежать).
class TrapsScreen extends StatelessWidget {
  const TrapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final traps = TaskRepository().getTraps();

    return Scaffold(
      appBar: AppBar(title: const Text('Ловушки ОГЭ')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: traps.length,
        itemBuilder: (context, i) {
          final trap = traps[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              title: Text(trap.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Нажмите, чтобы раскрыть'),
              onExpansionChanged: (expanded) {
                if (expanded) context.read<ProgressProvider>().markTrapViewed(trap.id);
              },
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Section(icon: Icons.error_outline, label: 'В чём ошибка', text: trap.mistake, color: AppColors.warning),
                      const SizedBox(height: 12),
                      _Section(icon: Icons.lightbulb_outline, label: 'Как избежать', text: trap.howToAvoid, color: AppColors.success),
                      if (trap.example != null && trap.example!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _Section(icon: Icons.calculate, label: 'Пример', text: trap.example!, color: AppColors.primary),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  final Color color;

  const _Section({required this.icon, required this.label, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(label, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
