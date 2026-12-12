import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gym_tracker/core/database/app_database.dart';
import 'package:gym_tracker/core/theme/app_theme.dart';
import 'package:gym_tracker/pages/progress/widgets/progress_chart_components.dart';

class MuscleFocusChart extends StatelessWidget {
  final List<ExerciseLog> logs;
  final List<Exercise> exercises;

  const MuscleFocusChart({
    super.key,
    required this.logs,
    required this.exercises,
  });

  // Paleta limitada e terrosa (AppColors.musclePalette): cada grupo muscular
  // recebe uma fatia distinguível; a legenda nomeada ao lado carrega a leitura.
  static const _muscleOrder = [
    'peito',
    'costas',
    'ombro',
    'bíceps',
    'tríceps',
    'quadríceps',
    'posterior',
    'glúteo',
    'panturrilha',
    'perna',
    'core',
  ];

  Color _getMuscleColor(String muscle) {
    final i = _muscleOrder.indexOf(muscle.toLowerCase());
    if (i < 0) return AppColors.warmGray;
    return AppColors.musclePalette[i % AppColors.musclePalette.length];
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, double> muscleVolumes = {};
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final exerciseMap = {for (final e in exercises) e.id: e};

    for (final log in logs) {
      final logDate = DateTime.tryParse(log.data);
      if (logDate == null || logDate.isBefore(thirtyDaysAgo)) continue;

      final ex = exerciseMap[log.exerciseId];
      if (ex == null) continue;

      final isUnilateral = ex.isUnilateral;
      final vol = LogDao.calcularVolume(log, isUnilateral: isUnilateral);

      muscleVolumes[ex.grupoMuscular] =
          (muscleVolumes[ex.grupoMuscular] ?? 0.0) + vol;
    }

    // Fallback to all logs if last 30 days is empty
    if (muscleVolumes.isEmpty) {
      for (final log in logs) {
        final ex = exerciseMap[log.exerciseId];
        if (ex == null) continue;
        final vol = LogDao.calcularVolume(log, isUnilateral: ex.isUnilateral);
        muscleVolumes[ex.grupoMuscular] =
            (muscleVolumes[ex.grupoMuscular] ?? 0.0) + vol;
      }
    }

    final totalVol = muscleVolumes.values.fold<double>(
      0.0,
      (sum, val) => sum + val,
    );

    if (muscleVolumes.isEmpty || totalVol == 0.0) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Histórico de treinos insuficiente para calcular distribuição.',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.onSurface, fontSize: 12),
          ),
        ),
      );
    }

    // Sort muscle groups by volume desc
    final sortedEntries = muscleVolumes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Fonte unica de percentuais: fatias e legenda leem a mesma lista,
    // entao os numeros nunca divergem entre grafico e legenda.
    final slices = [
      for (final entry in sortedEntries)
        (
          name: entry.key,
          value: entry.value,
          pct: totalVol > 0 ? (entry.value / totalVol) * 100 : 0.0,
          color: _getMuscleColor(entry.key),
        ),
    ];

    final pieSections = slices.map((s) {
      return PieChartSectionData(
        color: s.color,
        value: s.value,
        title: s.pct >= 5 ? '${s.pct.toStringAsFixed(0)}%' : '',
        radius: 35,
        titleStyle: AppTextStyles.mono(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.onPrimary,
        ),
      );
    }).toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProgressSectionLabel('DISTRIBUIÇÃO DE VOLUME POR MÚSCULO'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: SizedBox(
                    height: 110,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 20,
                        sections: pieSections,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: slices.map((slice) {
                      final entry = (key: slice.name, value: slice.value);
                      final percentage = slice.pct;
                      final color = slice.color;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: AppTextStyles.mono(
                                fontSize: 11,
                                color: context.onSurface,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// TAB 4: MEDIDAS CORPORAIS
// ═══════════════════════════════════════════════════════════════════
