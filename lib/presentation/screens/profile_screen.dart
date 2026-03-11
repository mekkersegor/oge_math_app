import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/providers/progress_provider.dart';

/// Профиль и статистика: карточки, линейный график за 7 дней, темы, ловушки.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final topicStats = progress.getTopicStats();
    final weak = progress.getWeakTopics();
    final topics = TaskRepository().getTopics();
    final topicTitles = {for (var t in topics) t.id: t.title};
    final byDay = progress.getCorrectAnswersByDayLast7Days();

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль и статистика')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Карточки общей статистики (сетка 2×2 — одинаковый размер плашек)
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;
                const aspectRatio = 0.9;
                final height = width / aspectRatio;
                return SizedBox(
                  height: height * 2 + 12,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: width,
                            height: height,
                            child: _StatCard(
                              title: 'Всего решено',
                              value: '${progress.totalAnswered}',
                              icon: Icons.assignment_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: width,
                            height: height,
                            child: _StatCard(
                              title: 'Процент успеха',
                              value: progress.totalAnswered == 0
                                  ? '—'
                                  : '${(progress.overallSuccessRate * 100).round()}%',
                              icon: Icons.percent_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          SizedBox(
                            width: width,
                            height: height,
                            child: _StatCard(
                              title: 'Изучено тем',
                              value: '${progress.topicsStudiedCount}',
                              icon: Icons.menu_book_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: width,
                            height: height,
                            child: _StatCard(
                              title: 'Просмотрено ловушек',
                              value: '${progress.trapsViewedCount}',
                              icon: Icons.lightbulb_outline_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            // Линейный график: правильные ответы за 7 дней
            Text(
              'Правильные ответы за 7 дней',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: _Last7DaysChart(byDay: byDay),
            ),
            const SizedBox(height: 24),
            Text('По темам', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...topics.map((topic) {
              final ts = topicStats[topic.id];
              if (ts == null) return const SizedBox.shrink();
              final isWeak = ts.total >= 3 && ts.successRate < 0.6;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  color: isWeak
                      ? Theme.of(context).colorScheme.errorContainer.withOpacity(0.3)
                      : null,
                  child: ListTile(
                    title: Text(topic.title),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(
                        value: ts.successRate,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation(
                          isWeak ? Theme.of(context).colorScheme.error : Colors.green,
                        ),
                      ),
                    ),
                    trailing: Text(
                      '${ts.correct}/${ts.total} (${(ts.successRate * 100).round()}%)',
                    ),
                  ),
                ),
              );
            }),
            if (weak.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
                  const SizedBox(width: 8),
                  Text(
                    'Слабые стороны — стоит повторить',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...weak.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${topicTitles[s.topicId] ?? s.topicId} — ${(s.successRate * 100).round()}%',
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Last7DaysChart extends StatelessWidget {
  const _Last7DaysChart({required this.byDay});

  final List<int> byDay;

  @override
  Widget build(BuildContext context) {
    final maxY = (byDay.isEmpty ? 1 : byDay.reduce((a, b) => a > b ? a : b));
    final yMax = maxY < 1 ? 1.0 : maxY.toDouble() + 0.5;
    final spots = <FlSpot>[];
    for (var i = 0; i < byDay.length; i++) {
      spots.add(FlSpot(i.toDouble(), byDay[i].toDouble()));
    }
    if (spots.isEmpty) {
      for (var i = 0; i < 7; i++) {
        spots.add(FlSpot(i.toDouble(), 0));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.only(top: 16, right: 16, left: 8, bottom: 8),
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: 6,
            minY: 0,
            maxY: yMax,
            gridData: FlGridData(show: true, drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            lineTouchData: LineTouchData(enabled: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) => Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx >= 0 && idx < 7) {
                      final label = idx == 6 ? 'Сегодня' : '−${6 - idx}';
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 10,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: Theme.of(context).colorScheme.primary,
                barWidth: 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                    radius: 3,
                    color: Theme.of(context).colorScheme.primary,
                    strokeWidth: 0,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 250),
        ),
      ),
    );
  }
}
