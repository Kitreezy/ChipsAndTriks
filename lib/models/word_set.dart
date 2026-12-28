import 'package:flutter/foundation.dart';

/// Модель набора слов для генерации названий чипов.
@immutable
class WordSet {
  const WordSet({required this.adjectives, required this.nouns});

  /// Прилагательные - первая часть составного названия.
  final List<String> adjectives;

  /// Существительные - вторая часть составного названия.
  final List<String> nouns;

  /// Максимум уникальных названий: однословные (прил. или сущ.)
  /// плюс пары «прилагательное + существительное».
  int get maxUniqueTitles =>
      adjectives.length + nouns.length + adjectives.length * nouns.length;

  /// Разбирает JSON-объект и валидирует данные.
  ///
  /// Требует ключи `adjectives` и `nouns` как списки непустых строк.
  /// Бросает [FormatException].
  factory WordSet.fromJson(Map<String, dynamic> json) {
    final List<String> adjectives = _parseWordList(json, 'adjectives');
    final List<String> nouns = _parseWordList(json, 'nouns');
    if (adjectives.isEmpty || nouns.isEmpty) {
      throw const FormatException('Списки слов не могут быть пустыми');
    }
    return WordSet(adjectives: adjectives, nouns: nouns);
  }

  static List<String> _parseWordList(
    Map<String, dynamic> json,
    String key,
  ) {
    final Object? raw = json[key];
    if (raw is! List) {
      throw FormatException('Поле "$key" должно быть списком');
    }
    final List<String> result = <String>[];
    final Set<String> seen = <String>{};
    for (final Object? item in raw) {
      if (item is! String) {
        throw FormatException('В "$key" есть нестроковое значение');
      }
      final String word = item.trim();
      if (word.isEmpty) {
        throw FormatException('В "$key" есть пустое слово');
      }
      if (seen.add(word)) {
        result.add(word);
      }
    }
    return result;
  }
}