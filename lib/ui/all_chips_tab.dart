import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/state/chips_controller.dart';
import 'package:chips_and_triks/state/chips_state.dart';
import 'package:chips_and_triks/ui/chips_wrap.dart';
import 'package:chips_and_triks/ui/widgets/empty_state.dart';
import 'package:flutter/material.dart';

/// Вкладка «Все чипы»: поиск и полный набор.
class AllChipsTab extends StatefulWidget {
  const AllChipsTab({super.key, required this.controller});

  final ChipsController controller;

  @override
  State<AllChipsTab> createState() => _AllChipsTabState();
}

class _AllChipsTabState extends State<AllChipsTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ChipsState state = widget.controller.state;
    if (state is! ChipsLoaded) {
      return const SizedBox.shrink();
    }

    final String query = _searchController.text.trim().toLowerCase();
    final List<ChipItem> chips = query.isEmpty
        ? state.chips
        : state.chips
            .where((ChipItem chip) => chip.title.toLowerCase().contains(query))
            .toList();

    return Column(
      children: <Widget>[
        _buildSearchField(),
        Expanded(child: _buildResults(chips)),
      ],
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: (String _) => setState(() {}),
        decoration: InputDecoration(
          hintText: AppStrings.searchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildResults(List<ChipItem> chips) {
    if (chips.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: AppStrings.noSearchResults,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: ChipsWrap(
        chips: chips,
        isSelected: widget.controller.isSelected,
        onToggle: widget.controller.toggle,
      ),
    );
  }
}