import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/ui/chip_label.dart';
import 'package:chips_and_triks/ui/widgets/chip_appear.dart';
import 'package:flutter/material.dart';

class ChipsWrap extends StatelessWidget {
  const ChipsWrap({
    super.key,
    required this.chips,
    required this.isSelected,
    required this.onToggle,
    this.stagger = false,
  });

  final List<ChipItem> chips;
  final bool Function(ChipItem chip) isSelected;
  final void Function(ChipItem chip) onToggle;
  final bool stagger;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final (int index, ChipItem chip) in chips.indexed)
          ChipAppear(
            key: ValueKey<String>(chip.title),
            delay: stagger
                ? Duration(milliseconds: index * 30)
                : Duration.zero,
            child: ChipLabel(
              chip: chip,
              selected: isSelected(chip),
              onToggle: () => onToggle(chip),
            ),
          ),
      ],
    );
  }
}