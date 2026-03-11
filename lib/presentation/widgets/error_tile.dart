import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Плитка с разбором ошибки (правильный ответ, подсказка).
class ErrorTile extends StatelessWidget {
  const ErrorTile({
    super.key,
    required this.isCorrect,
    required this.correctAnswer,
    this.message,
  });

  final bool isCorrect;
  final String correctAnswer;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final bgColor = isCorrect ? AppColors.success.withOpacity(0.12) : AppColors.error.withOpacity(0.12);
    final fgColor = isCorrect ? AppColors.success : AppColors.error;
    final icon = isCorrect ? Icons.check_circle : Icons.cancel;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fgColor.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fgColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect ? 'Верно!' : 'Неверно.',
                  style: TextStyle(
                    color: fgColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Правильный ответ: $correctAnswer',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (message != null && message!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(message!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
