import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/state/chips_controller.dart';
import 'package:chips_and_triks/state/chips_state.dart';
import 'package:chips_and_triks/ui/chip_label.dart';
import 'package:chips_and_triks/ui/chips_wrap.dart';
import 'package:chips_and_triks/ui/widgets/chip_appear.dart';
import 'package:chips_and_triks/ui/widgets/empty_state.dart';
import 'package:flutter/material.dart';

/// Вкладка «Все чипы»: поиск, превью-лента и полный список.
class AllChipsTab extends StatefulWidget {
  const AllChipsTab({super.key, required this.controller});

  final ChipsController controller;

  @override
  State<AllChipsTab> createState() => _AllChipsTabState();
}

class _AllChipsTabState extends State<AllChipsTab> {
  static const int _previewCount = 10;
  static const int _maxRecentSearches = 5;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final List<String> _recentSearches = <String>[];
  bool _showRecent = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocusChanged);
  }

  void _onSearchFocusChanged() {
    setState(() => _showRecent = _searchFocus.hasFocus);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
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

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _searchFocus.unfocus(),
      child: Column(
        children: <Widget>[
          _buildSearchArea(),
          Expanded(child: _buildChipsArea(chips)),
        ],
      ),
    );
  }

  Widget _buildSearchArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: <Widget>[
          _buildSearchField(),
          if (_showRecent && _recentSearches.isNotEmpty) _buildRecentSearches(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocus,
      onChanged: (String _) => setState(() {}),
      onSubmitted: _commitSearch,
      textInputAction: TextInputAction.search,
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
    );
  }

  void _commitSearch(String value) {
    final String query = value.trim();
    if (query.isEmpty) {
      return;
    }
    setState(() {
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
      if (_recentSearches.length > _maxRecentSearches) {
        _recentSearches.removeLast();
      }
    });
    _searchFocus.unfocus();
  }

  void _applyRecentSearch(String query) {
    _searchController.text = query;
    _searchFocus.unfocus();
    setState(() {});
  }

  Widget _buildRecentSearches() {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppStrings.recentSearches,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ),
          for (final String query in _recentSearches)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(query),
              onTap: () => _applyRecentSearch(query),
            ),
        ],
      ),
    );
  }

  Widget _buildChipsArea(List<ChipItem> chips) {
    final Widget content;
    if (chips.isEmpty) {
      content = const EmptyState(
        icon: Icons.search_off_rounded,
        title: AppStrings.noSearchResults,
      );
    } else if (_expanded) {
      content = _buildExpandedList(chips);
    } else {
      content = _buildPreviewStrip(chips);
    }

    if (widget.controller.generation == 0 || chips.isEmpty) {
      return content;
    }
    return Stack(
      children: <Widget>[
        content,
        Positioned.fill(
          child: IgnorePointer(child: _buildFlashOverlay()),
        ),
      ],
    );
  }

  Widget _buildFlashOverlay() {
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(widget.controller.generation),
      tween: Tween<double>(begin: 0.5, end: 0),
      duration: const Duration(milliseconds: 400),
      builder: (BuildContext context, double value, Widget? child) {
        return ColoredBox(
          color: Theme.of(context)
              .colorScheme
              .primary
              .withValues(alpha: value),
        );
      },
    );
  }

  Widget _buildExpandedList(List<ChipItem> chips) {
    return Column(
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextButton.icon(
              onPressed: () => setState(() => _expanded = false),
              icon: const Icon(Icons.expand_less),
              label: const Text(AppStrings.showLess),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: ChipsWrap(
              chips: chips,
              isSelected: widget.controller.isSelected,
              onToggle: _handleToggle,
              stagger: widget.controller.generation > 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewStrip(List<ChipItem> chips) {
    final bool hasMore = chips.length > _previewCount;
    final List<ChipItem> preview = hasMore
        ? chips.sublist(0, _previewCount)
        : chips;
    final bool staggered = widget.controller.generation > 0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (int index, ChipItem chip) in preview.indexed)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChipAppear(
                key: ValueKey<String>(chip.title),
                delay: staggered
                    ? Duration(milliseconds: index * 30)
                    : Duration.zero,
                child: ChipLabel(
                  chip: chip,
                  selected: widget.controller.isSelected(chip),
                  onToggle: () => _handleToggle(chip),
                ),
              ),
            ),
          if (hasMore)
            ActionChip(
              label: const Text('…'),
              onPressed: () {
                _searchFocus.unfocus();
                setState(() => _expanded = true);
              },
            ),
        ],
      ),
    );
  }

  void _handleToggle(ChipItem chip) {
    _searchFocus.unfocus();
    final bool wasSelected = widget.controller.isSelected(chip);
    widget.controller.toggle(chip);
    if (wasSelected) {
      _showUndoSnackBar(chip);
    }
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
}