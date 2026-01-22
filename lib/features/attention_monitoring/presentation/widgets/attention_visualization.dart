import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers.dart';

/// Widget to visualize attention score
class AttentionVisualization extends ConsumerWidget {
  const AttentionVisualization({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final attentionData = ref.watch(attentionMonitoringProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attention Score',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 24),

            // Current Score
            _buildScoreSection(
              context,
              label: 'Current Score',
              score: attentionData.currentScore,
              status: attentionData.status,
            ),
            const SizedBox(height: 24),

            // Average Score
            _buildScoreSection(
              context,
              label: 'Average Score',
              score: attentionData.averageScore,
              status: attentionData.status,
              isAverage: true,
            ),
            const SizedBox(height: 16),

            // Face Detection Status
            Row(
              children: [
                Icon(
                  attentionData.faceDetected ? Icons.face : Icons.face_retouching_off,
                  color: attentionData.faceDetected
                      ? AppColors.success
                      : AppColors.grey500,
                ),
                const SizedBox(width: 8),
                Text(
                  attentionData.faceDetected ? 'Face Detected' : 'No Face Detected',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: attentionData.faceDetected
                        ? AppColors.success
                        : AppColors.grey500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreSection(
    BuildContext context, {
    required String label,
    required double score,
    required String status,
    bool isAverage = false,
  }) {
    final theme = Theme.of(context);
    final percentage = (score * 100).round();
    
    Color scoreColor;
    switch (status) {
      case 'focused':
        scoreColor = AppColors.attentionFocused;
        break;
      case 'distracted':
        scoreColor = AppColors.attentionDistracted;
        break;
      default:
        scoreColor = AppColors.attentionIdle;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              '$percentage%',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scoreColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: score,
            minHeight: 12,
            backgroundColor: AppColors.grey200,
            valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
          ),
        ),
      ],
    );
  }
}
