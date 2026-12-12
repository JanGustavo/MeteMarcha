// lib/widgets/weekly_weight_banner.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/app_database.dart';
import '../core/providers/providers.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/week_utils.dart';
import '../core/utils/decimal_input_formatter.dart';

final weeklyWeightSnoozedProvider = StateProvider<bool>((ref) => false);

class WeeklyWeightBanner extends ConsumerWidget {
  const WeeklyWeightBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Card padrao no fluxo (nao e MaterialBanner).
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: context.surfaceColor,
              child: Icon(Icons.monitor_weight_rounded,
                  color: context.accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Peso desta semana ainda não registrado.',
                style: TextStyle(color: context.onBackground, fontSize: 13),
              ),
            ),
            TextButton(
              onPressed: () => _showDialog(context, ref),
              child: const Text('Registrar'),
            ),
            IconButton(
              tooltip: 'Lembrar em 24 horas',
              onPressed: () {
                ref.read(weeklyWeightSnoozedProvider.notifier).state = true;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Lembre-me em 24 horas'),
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  void _showDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardColor,
        title: const Text('Peso da semana'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              WeekUtils.formatWeekKey(WeekUtils.currentWeekKey()),
              style: TextStyle(color: context.onSurface, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [DecimalInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Peso (kg)',
                hintText: '80.5',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final peso =
                  double.tryParse(controller.text.replaceAll(',', '.'));
              if (peso == null || peso <= 0) return;

              await ref.read(profileDaoProvider).upsertWeeklyWeight(
                    WeekUtils.currentWeekKey(),
                    peso,
                  );
              // Atualiza também o pesoAtual do perfil
              await ref.read(profileDaoProvider).upsertProfile(
                    UserProfilesCompanion(pesoAtual: Value(peso)),
                  );

              // ignore: use_build_context_synchronously
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
