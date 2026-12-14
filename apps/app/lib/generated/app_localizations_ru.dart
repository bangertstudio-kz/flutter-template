// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Шаблон';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String startupFailed(String error) {
    return 'Приложение не запустилось.\n\n$error';
  }

  @override
  String get loading => '…';

  @override
  String get requestFailed => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get actionSend => 'Отправить';

  @override
  String get actionRecord => 'Записать';

  @override
  String get actionLog => 'Записать';

  @override
  String get actionCheck => 'Проверить';

  @override
  String get actionLocate => 'Найти';

  @override
  String get actionGet => 'GET';

  @override
  String get actionPick => 'Выбрать';

  @override
  String get actionSchedule => 'Через 10 с';

  @override
  String get actionLoad => 'Загрузить';

  @override
  String get actionAsk => 'Спросить';

  @override
  String get actionShare => 'Поделиться';

  @override
  String get actionRun => 'Запустить';

  @override
  String get actionRemote => 'Сервер';

  @override
  String get actionLocal => 'На устройстве';

  @override
  String get actionTry => 'Проверить';

  @override
  String get analyticsHint => 'Отправляет demo_tap во все подключённые сервисы';

  @override
  String get biometricsHint => 'Проверка Face ID / Touch ID / отпечатка';

  @override
  String get biometricsReason => 'Подтвердите, что это вы';

  @override
  String get crashHint => 'Записывает тестовую обработанную ошибку';

  @override
  String get geoHint => 'Определяет текущее местоположение';

  @override
  String get httpHint => 'GET / на API_BASE_URL, результат в логе';

  @override
  String get llmHint =>
      'Спрашивает модель на сервере или на устройстве, ответ в логе';

  @override
  String get llmMissing => 'Задайте LLM_API_KEY или LLM_LOCAL_MODEL_URL';

  @override
  String get loggerHint => 'Пишет строку в лог';

  @override
  String get mediaHint => 'Выбирает до 3 фото из галереи';

  @override
  String get notificationsHint => 'Планирует уведомление через 10 секунд';

  @override
  String get notificationsBody => 'Запланировано из демо';

  @override
  String get purchasesHint => 'Загружает PRODUCT_IDS и статус премиума';

  @override
  String get pushHint => 'Запрашивает разрешение, пишет токен в лог';

  @override
  String get reviewHint => 'Просит оценку (раз в 7 дней)';

  @override
  String get shareHint => 'Делится ссылкой через системное меню';

  @override
  String get signInHint => 'Входит, начало токена пишет в лог';

  @override
  String get signInMissing => 'Нет провайдера (см. GOOGLE_SERVER_CLIENT_ID)';

  @override
  String get socketHint => 'Отправляет сообщение на SOCKET_URL, ответ в логе';

  @override
  String get socketMissing => 'Задайте SOCKET_URL';

  @override
  String get storageHint => 'Пишет и читает ключ в обоих хранилищах';

  @override
  String get stateIdle => 'RequestNotifier: ещё не запускался';

  @override
  String stateLoading(String previous) {
    return 'Загрузка… (было $previous)';
  }

  @override
  String stateRan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запущен $count раз',
      few: 'Запущен $count раза',
      one: 'Запущен $count раз',
    );
    return '$_temp0';
  }
}
