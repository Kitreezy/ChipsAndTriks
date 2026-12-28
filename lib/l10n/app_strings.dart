/// Строки интерфейса. Единый источник текста (без локализации).
class AppStrings {
  const AppStrings._();

  // Общие
  static const String appTitle = 'Чипы';
  static const String regenerate = 'Перегенерировать';
  static const String themeToggle = 'Сменить тему';

  // Вкладки
  static const String allChipsTab = 'Все чипы';
  static const String selectedTab = 'Выбранные';

  // Поиск
  static const String searchHint = 'Поиск чипов';
  static const String recentSearches = 'Недавние запросы';
  static const String noSearchResults = 'Ничего не найдено';

  // Список чипов
  static const String showLess = 'Свернуть';

  // Пустое состояние «Выбранные»
  static const String emptySelectedTitle = 'Ничего не выбрано';
  static const String emptySelectedSubtitle = 'Выберите чипы во вкладке «Все чипы»';

  // Снятие чипа
  static const String chipRemoved = 'Чип снят';
  static const String undo = 'Отменить';

  // Очистка всего
  static const String clearAll = 'Очистить всё';
  static const String clearAllTitle = 'Очистить все выбранные?';
  static const String clearAllMessage = 'Все выбранные чипы будут сняты.';
  static const String cancel = 'Отмена';

  // Загрузка и ошибки
  static const String loadErrorTitle = 'Что-то пошло не так';
  static const String errorRead = 'Не удалось прочитать данные.';
  static const String errorParse = 'Не удалось разобрать данные.';
  static const String errorInsufficient = 'Недостаточно слов для генерации.';
  static const String retry = 'Повторить';

  /// Число выбранных чипов для бейджа.
  static String selectedCount(int count) => '$count';
}