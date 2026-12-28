import 'package:chips_and_triks/data/word_loader.dart';
import 'package:chips_and_triks/generation/chip_generator.dart';
import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/models/word_set.dart';
import 'package:chips_and_triks/models/words_exception.dart';
import 'package:chips_and_triks/state/chips_state.dart';
import 'package:flutter/foundation.dart';

/// Создаёт генератор для загруженного набора слов.
typedef ChipGeneratorFactory = ChipGenerator Function(WordSet words);

/// Модель состояния приложения: загрузка, выбор, перегенерация.
class ChipsController extends ChangeNotifier {
  ChipsController({
    required this.loader,
    required this.generatorFactory,
  });

  final WordLoader loader;
  final ChipGeneratorFactory generatorFactory;

  ChipsState _state = const ChipsLoading();
  ChipGenerator? _generator;
  bool _isLoading = false;
  bool _disposed = false;
  int _generation = 0;

  /// Текущее состояние.
  ChipsState get state => _state;

  /// Сколько раз выполнялась перегенерация.
  int get generation => _generation;

  /// Количество выбранных чипов.
  int get selectedCount {
    final ChipsState s = _state;
    return s is ChipsLoaded ? s.selected.length : 0;
  }

  /// Выбран ли [chip].
  bool isSelected(ChipItem chip) {
    final ChipsState s = _state;
    return s is ChipsLoaded && s.selected.contains(chip);
  }

  /// Загружает слова и генерирует начальный набор.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _generation = 0;
    _generator = null;
    _state = const ChipsLoading();
    _notify();

    try {
      final WordSet words = await loader.load();
      final ChipGenerator generator = generatorFactory(words);
      _generator = generator;
      _state = ChipsLoaded(
        chips: generator.generate(),
        selected: <ChipItem>{},
      );
    } on WordDataException catch (e) {
      _state = ChipsFailure(_messageFor(e.kind));
    } finally {
      _isLoading = false;
    }
    _notify();
  }

  /// Генерирует новый случайный набор, сохраняя выбранные чипы.
  void regenerate() {
    final ChipsState current = _state;
    if (current is! ChipsLoaded) return;
    final ChipGenerator generator = _generator!;

    final List<ChipItem> newChips = generator.generate();
    final Set<ChipItem> retained = <ChipItem>{
      for (final ChipItem chip in current.selected)
        if (newChips.contains(chip)) chip,
    };
    _state = ChipsLoaded(chips: newChips, selected: retained);
    _generation++;
    _notify();
  }

  /// Добавляет или снимает выбор с [chip].
  void toggle(ChipItem chip) {
    final ChipsState current = _state;
    if (current is! ChipsLoaded) return;
    final Set<ChipItem> selected = {...current.selected};
    if (!selected.remove(chip)) {
      selected.add(chip);
    }
    _state = ChipsLoaded(chips: current.chips, selected: selected);
    _notify();
  }

  /// Снимает выбор со всех чипов.
  void clearSelection() {
    final ChipsState current = _state;
    if (current is! ChipsLoaded) return;
    if (current.selected.isEmpty) return;
    _state = ChipsLoaded(chips: current.chips, selected: <ChipItem>{});
    _notify();
  }

  String _messageFor(WordDataExceptionKind kind) {
    switch (kind) {
      case WordDataExceptionKind.read:
        return AppStrings.errorRead;
      case WordDataExceptionKind.parse:
        return AppStrings.errorParse;
      case WordDataExceptionKind.insufficient:
        return AppStrings.errorInsufficient;
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}