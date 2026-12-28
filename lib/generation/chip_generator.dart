import 'dart:math';

import 'package:chips_and_triks/models/chip.dart';
import 'package:chips_and_triks/models/word_set.dart';
import 'package:chips_and_triks/models/words_exception.dart';

/// Генератор набора чипов из заготовленных слов.
///
/// [Random] передаётся через конструктор - это делает генерацию
/// воспроизводимой в тестах (передать `Random` с фиксированным seed).
class ChipGenerator {
  ChipGenerator({required this.words, Random? random})
      : _random = random ?? Random();

  final WordSet words;
  final Random _random;

  /// Диапазон количества чипов в наборе.
  static const int minChips = 30;
  static const int maxChips = 80;

  /// Генерирует набор уникальных чипов.
  List<ChipItem> generate({int? count}) {
    final int target = count ??
        minChips + _random.nextInt(maxChips - minChips + 1);
    if (target < 1) {
      throw ArgumentError.value(target, 'count', 'Должно быть положительным');
    }
    if (target > words.maxUniqueTitles) {
      throw const WordDataException(WordDataExceptionKind.insufficient);
    }

    final List<ChipItem> chips = <ChipItem>[];
    final Set<String> used = <String>{};
    final int maxAttempts = target * 20; // страховка от зацикливания

    for (int attempt = 0;
        chips.length < target && attempt < maxAttempts;
        attempt++) {
      final String title = _randomTitle();
      if (used.add(title)) {
        chips.add(ChipItem(title: title));
      }
    }

    if (chips.length < target) {
      // Теоретически недостижимо после проверки ёмкости, но навсякий случай.
      throw const WordDataException(WordDataExceptionKind.insufficient);
    }

    return chips;
  }

  String _randomTitle() {
    final bool twoWords = _random.nextBool();
    if (twoWords) {
      return '${_pick(words.adjectives)} ${_pick(words.nouns)}';
    }
    // Одно слово: прилагательное или существительное.
    return _random.nextBool()
        ? _pick(words.adjectives)
        : _pick(words.nouns);
  }

  String _pick(List<String> options) =>
      options[_random.nextInt(options.length)];
}