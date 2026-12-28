import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/ui/chip_label.dart';
import 'package:flutter/material.dart';

class ChipsWrap extends StatelessWidget {
  const ChipsWrap({
    super.key,
    required this.chips,
    required this.isSelected,
    required this.onToggle,
  });

  final List<ChipItem> chips;
  final bool Function(ChipItem chip) isSelected;
  final void Function(ChipItem chip) onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final ChipItem chip in chips)
          ChipLabel(
            chip: chip,
            selected: isSelected(chip),
            onToggle: () => onToggle(chip),
          ),
      ],
    );
  }
}