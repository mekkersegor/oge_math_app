import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Круговой индикатор прогресса (доля верных ответов).
class ProgressIndicatorWidget extends StatelessWidget {
  const ProgressIndicatorWidget({
    super.key,
    required this.value,
    this.size = 80,
    this.strokeWidth = 8,
    this.label,
  });

  /// 0.0 .. 1.0
  final double value;
  final double size;
  final double strokeWidth;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final color = value >= 0.6 ? AppColors.success : (value >= 0.3 ? AppColors.warning : AppColors.error);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0),
            strokeWidth: strokeWidth,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          if (label != null)
            Text(
              label!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
        ],
      ),
    );
  }
}
