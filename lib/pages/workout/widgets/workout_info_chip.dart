import 'package:flutter/material.dart';
import 'package:gym_tracker/core/widgets/design_components.dart';

class WorkoutInfoChip extends StatelessWidget {
  final String label;
  const WorkoutInfoChip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return CartadaTag(label: label, tone: CartadaTagTone.neutral);
  }
}
