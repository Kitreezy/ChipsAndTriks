import 'package:chips_and_triks/models/chip.dart';

/// Состояние приложения.
sealed class ChipsState {
  const ChipsState();
}

/// Данные загружаются.
final class ChipsLoading extends ChipsState {
  const ChipsLoading();
}

/// Загрузка или генерация завершилась ошибкой.
final class ChipsFailure extends ChipsState {
  const ChipsFailure(this.message);

  final String message;
}

/// Полный набор чипов и выбранные.
final class ChipsLoaded extends ChipsState {
  ChipsLoaded({
    required List<ChipItem> chips,
    required Set<ChipItem> selected,
  })  : chips = List.unmodifiable(chips),
        selected = Set.unmodifiable(selected);

  /// Все чипы текущего набора.
  final List<ChipItem> chips;

  /// Выбранные чипы.
  final Set<ChipItem> selected;
}