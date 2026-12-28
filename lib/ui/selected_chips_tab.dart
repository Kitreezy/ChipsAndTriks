import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/state/chips_controller.dart';
import 'package:chips_and_triks/state/chips_state.dart';
import 'package:chips_and_triks/ui/chips_wrap.dart';
import 'package:chips_and_triks/ui/widgets/empty_state.dart';
import 'package:flutter/material.dart';

/// Вкладка «Выбранные»: выбранные чипы или пустое состояние.
class SelectedChipsTab extends StatelessWidget {
  const SelectedChipsTab({super.key, required this.controller});

  final ChipsController controller;

  @override
  Widget build(BuildContext context) {
    final ChipsState state = controller.state;
    if (state is! ChipsLoaded) {
      return const SizedBox.shrink();
    }

    final List<ChipItem> selected = state.selected.toList();
    if (selected.isEmpty) {
      return const EmptyState(
        icon: Icons.visibility_outlined,
        title: AppStrings.emptySelectedTitle,
        subtitle: AppStrings.emptySelectedSubtitle,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ChipsWrap(
        chips: selected,
        isSelected: (_) => true,
        onToggle: controller.toggle,
      ),
    );
  }
}