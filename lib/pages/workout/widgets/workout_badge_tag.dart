import 'package:flutter/material.dart';
import 'package:gym_tracker/core/theme/app_theme.dart';
import 'package:gym_tracker/core/widgets/design_components.dart';

class WorkoutBadgeTag extends StatelessWidget {
  final String label;
  final IconData icon;

  /// Cor explícita; se omitida, usa o acento CARTADA aware de tema.
  final Color? color;

  const WorkoutBadgeTag({
    super.key,
    required this.label,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CartadaTag(
      label: label,
      icon: icon,
      color: color ?? context.accent,
    );
  }
}
