import 'dart:convert';

import 'package:chips_and_triks/models/word_set.dart';
import 'package:chips_and_triks/models/words_exception.dart';

/// Функция чтения исходного текста данных (в проде — из ассета).
typedef AssetReader = Future<String> Function();

/// Асинхронный загрузчик набора слов.
class WordLoader {
  const WordLoader({required this.read});

  final AssetReader read;

  /// Читает, разбирает JSON и валидирует данные.
  Future<WordSet> load() async {
    try {
      final String raw = await read();
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Корень JSON должен быть объектом');
      }
      return WordSet.fromJson(decoded);
    } on FormatException {
      throw const WordDataException(WordDataExceptionKind.parse);
    } catch (_) {
      // Любая другая ошибка (например, недоступный ассет).
      throw const WordDataException(WordDataExceptionKind.read);
    }
  }
}