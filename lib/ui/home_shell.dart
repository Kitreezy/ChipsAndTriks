import 'dart:async';

import 'package:chips_and_triks/data/word_loader.dart';
import 'package:chips_and_triks/generation/chip_generator.dart';
import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/state/chips_controller.dart';
import 'package:chips_and_triks/state/chips_state.dart';
import 'package:chips_and_triks/ui/all_chips_tab.dart';
import 'package:chips_and_triks/ui/selected_chips_tab.dart';
import 'package:chips_and_triks/ui/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Главный экран: AppBar, вкладки и нижняя навигация.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final ChipsController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = ChipsController(
      loader: WordLoader(
        read: () => rootBundle.loadString('assets/data/words.json'),
      ),
      generatorFactory: (words) => ChipGenerator(words: words),
    );
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.appTitle),
            actions: <Widget>[
              IconButton(
                tooltip: AppStrings.regenerate,
                onPressed: _controller.regenerate,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: _buildBody(),
          bottomNavigationBar: _buildNavigationBar(),
        );
      },
    );
  }

  Widget _buildBody() {
    final ChipsState state = _controller.state;
    return switch (state) {
      ChipsLoading() => const Center(child: CircularProgressIndicator()),
      ChipsFailure(:final message) => ErrorView(
          message: message,
          onRetry: () => unawaited(_controller.load()),
        ),
      ChipsLoaded() => IndexedStack(
          index: _selectedIndex,
          children: <Widget>[
            AllChipsTab(controller: _controller),
            SelectedChipsTab(controller: _controller),
          ],
        ),
    };
  }

  Widget _buildNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (int index) => setState(() => _selectedIndex = index),
      items: <BottomNavigationBarItem>[
        const BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: AppStrings.allChipsTab,
        ),
        BottomNavigationBarItem(
          icon: _buildSelectedTabIcon(),
          label: AppStrings.selectedTab,
        ),
      ],
    );
  }

  Widget _buildSelectedTabIcon() {
    final int count = _controller.selectedCount;
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: Theme.of(context).colorScheme.primary,
      textColor: Theme.of(context).colorScheme.onPrimary,
      label: Text(AppStrings.selectedCount(count)),
      child: const Icon(Icons.star_rounded),
    );
  }
}