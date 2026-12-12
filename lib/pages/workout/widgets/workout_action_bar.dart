import 'package:flutter/material.dart';
import 'package:gym_tracker/core/theme/app_theme.dart';
import 'package:gym_tracker/core/widgets/design_components.dart';

class WorkoutActionBar extends StatelessWidget {
  final bool isLast;
  final bool resting;
  final bool hasSets;
  final VoidCallback onSkip;
  final VoidCallback onSalvarSerie;
  final VoidCallback onProximo;

  const WorkoutActionBar({
    super.key,
    required this.isLast,
    required this.resting,
    required this.hasSets,
    required this.onSkip,
    required this.onSalvarSerie,
    required this.onProximo,
  });

  @override
  Widget build(BuildContext context) {
    // Um primario obvio por momento: Salvar Serie durante o exercicio;
    // Finalizar no ultimo. O outro vira secundario discreto. Alvos grandes
    // (tema: minimo 48dp) para dedo suado e tela longe.
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(top: BorderSide(color: context.divider)),
      ),
      child: Row(
        children: [
          TextButton(
            onPressed: onSkip,
            child: const Text('Pular'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: isLast
                ? CartadaSecondaryButton(
                    onPressed: resting ? null : onSalvarSerie,
                    icon: Icons.add_rounded,
                    child: const Text('Salvar Série'),
                  )
                : CartadaPrimaryButton(
                    onPressed: resting ? null : onSalvarSerie,
                    icon: Icons.add_rounded,
                    child: const Text('Salvar Série'),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: isLast
                ? CartadaPrimaryButton(
                    onPressed: onProximo,
                    icon: Icons.flag_rounded,
                    child: const Text('Finalizar'),
                  )
                : CartadaSecondaryButton(
                    onPressed: onProximo,
                    icon: Icons.arrow_forward_rounded,
                    child: const Text('Próximo'),
                  ),
          ),
        ],
      ),
    );
  }
}
