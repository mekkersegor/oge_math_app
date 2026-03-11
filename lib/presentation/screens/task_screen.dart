import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/youtube_utils.dart';
import '../../domain/providers/progress_provider.dart';
import '../../domain/providers/task_provider.dart';
import 'video_review_screen.dart';

/// Экран решения задачи: верхняя панель, текст задачи, ввод ответа, проверка, BottomSheet с результатом.
class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.watch<TaskProvider>().currentTopic?.title ?? 'Задание'),
      ),
      body: const _TaskBody(),
    );
  }
}

class _TaskBody extends StatefulWidget {
  const _TaskBody();

  @override
  State<_TaskBody> createState() => _TaskBodyState();
}

class _TaskBodyState extends State<_TaskBody> with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  bool _isButtonPressed = false;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _submit() {
    final tp = context.read<TaskProvider>();
    final pp = context.read<ProgressProvider>();
    if (tp.answered || tp.currentTask == null) return;
    setState(() => _isButtonPressed = true);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(() => _isButtonPressed = false);
    });
    final task = tp.currentTask!;
    final raw = _controller.text.trim();
    final correct = tp.checkAnswer(raw);
    pp.addRecord(task.stringId, task.topicId, correct);
    if (correct) {
      _scaleController.forward(from: 0);
      // Зелёное уведомление с кнопкой «Далее»
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,
          content: const Text('Верно!'),
          action: SnackBarAction(
            label: 'Далее',
            textColor: Colors.white,
            onPressed: () {
              _controller.clear();
              _scaleController.reset();
              context.read<TaskProvider>().nextTask();
            },
          ),
        ),
      );
    } else {
      _showResultBottomSheet(context, false, task.explanationUrl);
    }
  }

  void _showResultBottomSheet(BuildContext context, bool correct, String explanationUrl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ResultSheet(
        isCorrect: correct,
        explanationUrl: explanationUrl,
        onNext: () {
          Navigator.of(ctx).pop();
          _controller.clear();
          _scaleController.reset();
          context.read<TaskProvider>().nextTask();
        },
        onWatchReview: () {
          Navigator.of(ctx).pop();
          final videoId = extractYoutubeVideoId(explanationUrl);
          if (videoId != null) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VideoReviewScreen(videoId: videoId),
              ),
            );
          } else if (explanationUrl.trim().isNotEmpty) {
            showDialog(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Разбор'),
                content: SingleChildScrollView(child: Text(explanationUrl)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(c).pop(),
                    child: const Text('Закрыть'),
                  ),
                ],
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Разбор недоступен для этой задачи')),
            );
          }
        },
        onTryAgain: () {
          Navigator.of(ctx).pop();
          _controller.clear();
          _scaleController.reset();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TaskProvider>();
    final task = tp.currentTask;
    if (task == null) {
      return const Center(child: Text('Нет заданий'));
    }
    final total = tp.tasks.length;
    final currentNum = tp.currentIndex + 1;
    final progress = total > 0 ? currentNum / total : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Верхняя панель: номер задания и индикатор прогресса
          Row(
            children: [
              Text(
                'Задание $currentNum из $total',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Текст задачи (крупный шрифт)
          Text(
            task.questionText,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  height: 1.4,
                  fontSize: 18,
                ),
          ),
          const SizedBox(height: 28),
          // Поле ввода: при правильном ответе плавно увеличивается и «прыгает»
          AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              final scale = 1.0 + 0.08 * _scaleAnimation.value;
              return Transform.scale(
                scale: scale,
                alignment: Alignment.centerLeft,
                child: child,
              );
            },
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Ваш ответ',
                border: OutlineInputBorder(),
                hintText: 'Введите число или краткий ответ',
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: 16),
          // Сообщение о результате с плавным появлением
          AnimatedOpacity(
            opacity: tp.answered ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 400),
            child: tp.lastCorrect != null
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: tp.lastCorrect!
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: tp.lastCorrect!
                            ? Colors.green.shade200
                            : Colors.red.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          tp.lastCorrect! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          color: tp.lastCorrect! ? Colors.green.shade700 : Colors.red.shade700,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tp.lastCorrect! ? 'Верно!' : 'Неверный ответ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tp.lastCorrect! ? Colors.green.shade900 : Colors.red.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (tp.answered) const SizedBox(height: 16),
          const SizedBox(height: 24),
          // Кнопка «Проверить» с плавной сменой цвета при нажатии
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: Material(
              color: _isButtonPressed
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.7)
                  : Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: tp.answered ? null : _submit,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  child: Text(
                    'Проверить',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultSheet extends StatelessWidget {
  const _ResultSheet({
    required this.isCorrect,
    required this.explanationUrl,
    required this.onNext,
    required this.onWatchReview,
    required this.onTryAgain,
  });

  final bool isCorrect;
  final String explanationUrl;
  final VoidCallback onNext;
  final VoidCallback onWatchReview;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? Colors.green : Colors.red;
    final hasVideo = extractYoutubeVideoId(explanationUrl) != null;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 56,
              color: color.shade700,
            ),
            const SizedBox(height: 16),
            Text(
              isCorrect ? 'Верно!' : 'Ошибка! Хочешь разобраться?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color.shade900,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            if (isCorrect)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onNext,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Далее'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              )
            else ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onWatchReview,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Смотреть видеоразбор'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onTryAgain,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Решить ещё раз'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade800,
                    side: BorderSide(color: Colors.red.shade700),
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onNext,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Следующая задача'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
