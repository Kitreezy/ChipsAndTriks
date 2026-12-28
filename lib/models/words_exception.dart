/// Причина ошибки данных о словах.
enum WordDataExceptionKind {
  /// Не удалось прочитать файл.
  read,
  /// JSON некорректен или поля имеют неверный тип/пустые значения.
  parse,
  /// Недостаточно уникальных комбинаций для генерации.
  insufficient,
}

/// Исключение загрузки, валидации или генерации данных о словах.
class WordDataException implements Exception {
  const WordDataException(this.kind);

  final WordDataExceptionKind kind;

  @override
  String toString() => 'WordDataException($kind)';
}