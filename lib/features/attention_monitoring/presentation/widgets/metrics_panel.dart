import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers.dart';

/// Widget to display metrics panel
class MetricsPanel extends ConsumerWidget {
  const MetricsPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final attentionData = ref.watch(attentionMonitoringProvider);
    final userSession = ref.watch(userSessionProvider);
    final currentActivity = ref.watch(currentActivityProvider);

    final timeFormat = DateFormat('HH:mm:ss');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Session Metrics',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Metrics Grid
            _buildMetricRow(
              context,
              icon: Icons.language,
              label: 'Language',
              value: _getLanguageName(userSession.selectedLanguage),
            ),
            const Divider(height: 24),

            _buildMetricRow(
              context,
              icon: Icons.model_training,
              label: 'NLU Model',
              value: userSession.activeNLUModel,
            ),
            const Divider(height: 24),

            _buildMetricRow(
              context,
              icon: Icons.schedule,
              label: 'Last Update',
              value: timeFormat.format(attentionData.timestamp),
            ),

            if (currentActivity.hasActiveLesson) ...[
              const Divider(height: 24),
              _buildMetricRow(
                context,
                icon: Icons.book,
                label: 'Current Lesson',
                value: currentActivity.lessonId ?? 'None',
              ),
              const Divider(height: 24),
              _buildMetricRow(
                context,
                icon: Icons.assessment,
                label: 'Progress',
                value: '${currentActivity.progressPercentage}%',
              ),
            ],

            const SizedBox(height: 24),

            // Status Legend
            Text(
              'Status Legend',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            _buildLegendItem(
              context,
              color: AppColors.attentionFocused,
              label: 'Focused',
              description: 'High attention, eyes on screen',
            ),
            const SizedBox(height: 8),

            _buildLegendItem(
              context,
              color: AppColors.attentionDistracted,
              label: 'Distracted',
              description: 'Medium attention, occasional look away',
            ),
            const SizedBox(height: 8),

            _buildLegendItem(
              context,
              color: AppColors.attentionIdle,
              label: 'Idle',
              description: 'Low attention or no face detected',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required Color color,
    required String label,
    required String description,
  }) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 16,
          height: 16,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'es':
        return 'Spanish';
      case 'fr':
        return 'French';
      default:
        return code.toUpperCase();
    }
  }
}
