import 'dart:async';

import 'package:chips_and_triks/models/chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Отдельный чип (FilterChip).
class ChipLabel extends StatelessWidget {
  const ChipLabel({
    super.key,
    required this.chip,
    required this.selected,
    required this.onToggle,
  });

  final ChipItem chip;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(chip.title),
      selected: selected,
      onSelected: (bool isSelected) {
        if (isSelected) {
          unawaited(HapticFeedback.selectionClick());
        } else {
          unawaited(HapticFeedback.lightImpact());
        }
        onToggle();
      },
    );
  }
}