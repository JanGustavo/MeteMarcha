import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Icone proprio por conquista (Material, contido, sem arte de jogo).
IconData achievementIconFor(String id) => switch (id) {
      'bench_press' => Icons.fitness_center_rounded,
      'squat' => Icons.accessibility_new_rounded,
      'deadlift' => Icons.sports_gymnastics_rounded,
      'biceps' => Icons.sports_mma_rounded,
      'back' => Icons.rowing_rounded,
      'calves' => Icons.directions_walk_rounded,
      'abs' => Icons.grid_view_rounded,
      'workouts_count' => Icons.checklist_rounded,
      'week_streak' => Icons.date_range_rounded,
      'total_volume' => Icons.stacked_line_chart_rounded,
      'cardio_distance' => Icons.directions_run_rounded,
      'cardio_duration' => Icons.timer_rounded,
      'cardio_sessions' => Icons.favorite_rounded,
      _ => Icons.emoji_events_rounded,
    };

// Emblema solido CARTADA de conquista: circulo na cor dessaturada do nivel
// (bronze/prata/ouro contidos) com icone central. Substitui as artes PNG
// douradas/azuis com glow, que destoavam da identidade.
class AchievementImage extends StatelessWidget {
  final String achievementId;
  final String? levelName; // Bronze, Prata, Ouro, ou null
  final IconData fallbackIcon;
  final double size;
  final bool isLocked;

  const AchievementImage({
    super.key,
    required this.achievementId,
    this.levelName,
    this.fallbackIcon = Icons.emoji_events_rounded,
    required this.size,
    this.isLocked = false,
  });

  (Color, Color) _colors(BuildContext context) {
    if (isLocked) return (context.surfaceColor, context.divider);
    return switch (levelName) {
      'Bronze' => (AppColors.medalBronze, AppColors.medalBronzeLight),
      'Prata' => (AppColors.medalSilver, AppColors.medalSilverLight),
      'Ouro' => (AppColors.medalGold, AppColors.medalGoldLight),
      _ => (context.surfaceColor, context.divider),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (fill, ring) = _colors(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: size * 0.06),
      ),
      child: Center(
        child: Icon(
          isLocked ? Icons.lock_rounded : fallbackIcon,
          size: size * 0.52,
          color: isLocked ? context.onSurface : AppColors.onPrimary,
        ),
      ),
    );
  }
}
