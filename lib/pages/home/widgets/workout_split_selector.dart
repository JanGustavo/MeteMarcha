import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class WorkoutSplitSelector extends StatelessWidget {
  const WorkoutSplitSelector(
      {super.key,
      required this.name,
      required this.selected,
      required this.onSelect,
      required this.onOptions});
  final String name;
  final bool selected;
  final VoidCallback onSelect, onOptions;
  @override
  Widget build(BuildContext context) {
    return Material(
        color: selected
            ? context.accent.withValues(alpha: .14)
            : context.surfaceColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            side:
                BorderSide(color: selected ? context.accent : context.divider)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: onSelect,
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Text(name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600))))),
          IconButton(
              tooltip: 'Opções de $name',
              onPressed: onOptions,
              icon: const Icon(Icons.more_horiz))
        ]));
  }
}

/// Chip de ação no mesmo desenho do seletor de divisão (mesma altura/raio).
class SplitActionChip extends StatelessWidget {
  const SplitActionChip(
      {super.key, required this.label, required this.icon, this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: BorderSide(color: context.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18, color: context.accent),
            const SizedBox(width: 6),
            Text(label,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
