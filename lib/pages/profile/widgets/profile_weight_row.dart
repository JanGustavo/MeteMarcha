import 'package:flutter/material.dart';
import 'package:gym_tracker/core/database/app_database.dart';
import 'package:gym_tracker/core/theme/app_theme.dart';
import 'package:gym_tracker/core/utils/week_utils.dart';

class ProfileWeightRow extends StatelessWidget {
  final WeeklyWeight weight;
  final bool isCurrentWeek;

  /// Peso da semana anterior (para o delta); nulo na primeira semana.
  final WeeklyWeight? previousWeight;
  const ProfileWeightRow({
    super.key,
    required this.weight,
    required this.isCurrentWeek,
    this.previousWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(
          color: isCurrentWeek
              ? context.accent.withValues(alpha: 0.4)
              : context.divider,
        ),
      ),
      child: ListTile(
        leading: Icon(
          Icons.monitor_weight_rounded,
          color: isCurrentWeek ? context.accent : context.onSurface,
          size: 22,
        ),
        title: Text(
          '${weight.peso.toStringAsFixed(1)} kg',
          style: AppTextStyles.mono(
            fontSize: 15,
            fontWeight: isCurrentWeek ? FontWeight.w700 : FontWeight.w400,
            color: context.onBackground,
          ),
        ),
        subtitle: Text(WeekUtils.formatDateWithWeekday(weight.data)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              WeekUtils.formatWeekKey(weight.semana),
              style: AppTextStyles.mono(fontSize: 11, color: context.onSurface),
            ),
            if (previousWeight != null)
              Text(
                '${(weight.peso - previousWeight!.peso) >= 0 ? '+' : ''}${(weight.peso - previousWeight!.peso).toStringAsFixed(1)} kg',
                style:
                    AppTextStyles.mono(fontSize: 11, color: context.onSurface),
              ),
          ],
        ),
      ),
    );
  }
}
