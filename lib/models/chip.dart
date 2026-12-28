import 'package:flutter/foundation.dart';

/// Модель чипа
@immutable
class ChipItem {
  const ChipItem({required this.title});

  final String title;

  String get id => title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ChipItem && other.title == title);

  @override
  int get hashCode => title.hashCode;

  @override
  String toString() => 'ChipItem($title)';
}