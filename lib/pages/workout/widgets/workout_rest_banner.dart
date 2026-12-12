import 'package:flutter/material.dart';
import 'package:gym_tracker/core/theme/app_theme.dart';

class WorkoutRestBanner extends StatelessWidget {
  final int left;
  final int total;
  final VoidCallback onSkip;
  final Function(int) onAdjust;

  /// Nome do próximo exercício (próximo da lista), se houver.
  final String? nextExerciseName;

  const WorkoutRestBanner({
    super.key,
    required this.left,
    required this.total,
    required this.onSkip,
    required this.onAdjust,
    this.nextExerciseName,
  });

  Widget _buildAdjustButton(BuildContext context, String label, int seconds) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 40,
      child: OutlinedButton(
        onPressed: () => onAdjust(seconds),
        child: Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? left / total : 0.0;
    final m = (left ~/ 60).toString().padLeft(2, '0');
    final s = (left % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(bottom: BorderSide(color: context.divider)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Tempo restante em mono grande, sempre visivel.
              Text(
                '$m:$s',
                style: AppTextStyles.mono(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: context.accent,
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  backgroundColor: context.divider,
                  valueColor: AlwaysStoppedAnimation(context.accent),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'DESCANSO',
                      style: AppTextStyles.descriptor(context.onSurface),
                    ),
                    const SizedBox(height: 2),
                    if (nextExerciseName != null &&
                        nextExerciseName!.isNotEmpty)
                      Text(
                        'Próximo: $nextExerciseName',
                        maxLines: 2,
                        style: TextStyle(
                            color: context.onBackground,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      )
                    else
                      Text(
                        'Próxima série quando pronto',
                        style:
                            TextStyle(color: context.onSurface, fontSize: 12),
                      ),
                  ],
                ),
              ),
              TextButton(onPressed: onSkip, child: const Text('Pular')),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAdjustButton(context, '-30s', -30),
                _buildAdjustButton(context, '-15s', -15),
                _buildAdjustButton(context, '+15s', 15),
                _buildAdjustButton(context, '+30s', 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
