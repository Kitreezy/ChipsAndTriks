import 'dart:async';

import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/state/chips_controller.dart';
import 'package:chips_and_triks/state/chips_state.dart';
import 'package:chips_and_triks/ui/chips_wrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Вкладка «Выбранные»: выбранные чипы, отмена и очистка.
class SelectedChipsTab extends StatefulWidget {
  const SelectedChipsTab({super.key, required this.controller});

  final ChipsController controller;

  @override
  State<SelectedChipsTab> createState() => _SelectedChipsTabState();
}

class _SelectedChipsTabState extends State<SelectedChipsTab> {
  @override
  Widget build(BuildContext context) {
    final ChipsState state = widget.controller.state;
    if (state is! ChipsLoaded) {
      return const SizedBox.shrink();
    }

    final List<ChipItem> selected = state.selected.toList();
    if (selected.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: <Widget>[
        _buildClearAllButton(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: ChipsWrap(
                key: ValueKey<String>(
                  selected.map((ChipItem chip) => chip.title).join('\u0001'),
                ),
                chips: selected,
                isSelected: (_) => true,
                onToggle: _handleToggle,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('\u{1F440}', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              AppStrings.emptySelectedTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.emptySelectedSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClearAllButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: TextButton.icon(
          onPressed: _confirmClearAll,
          icon: const Icon(Icons.delete_outline),
          label: const Text(AppStrings.clearAll),
        ),
      ),
    );
  }

  void _handleToggle(ChipItem chip) {
    widget.controller.toggle(chip);
    _showUndoSnackBar(chip);
  }

  void _showUndoSnackBar(ChipItem chip) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: const Text(AppStrings.chipRemoved),
          action: SnackBarAction(
            label: AppStrings.undo,
            onPressed: () => widget.controller.toggle(chip),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll() async {
    unawaited(HapticFeedback.selectionClick());
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(AppStrings.clearAllTitle),
          content: const Text(AppStrings.clearAllMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(AppStrings.clearAll),
            ),
          ],
        );
      },
    );
    if (confirmed ?? false) {
      widget.controller.clearSelection();
    }
  }
}