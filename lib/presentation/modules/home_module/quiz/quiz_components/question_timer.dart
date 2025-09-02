import 'package:flutter/material.dart';

class QuestionTimer extends StatelessWidget {
  const QuestionTimer({
    super.key,
    required this.remaining,
    required this.total,
    this.sizeFactor = 0.2, // ekranın kısa kenarının oranı, dışarıdan ver
  });

  final int remaining;
  final int total;
  final double sizeFactor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final double base = size.width < size.height ? size.width : size.height;
    final double timerSize = base * sizeFactor;

    final double progress =
        total > 0 ? (remaining.clamp(0, total) / total) : 0.0;

    return SizedBox(
      width: timerSize,
      height: timerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Arka plan çemberi
          CircularProgressIndicator(
            value: 1,
            strokeWidth: 6,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.onSurface.withOpacity(0.08),
            ),
          ),

          // İlerleme çemberi
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 6,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),

          // Ortadaki kalan saniye
          Text(
            '$remaining',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
