import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон'**
  String get appTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingsTheme;

  /// No description provided for @settingsLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguage;

  /// No description provided for @settingsSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системная'**
  String get settingsSystem;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// Shown when the services could not be built.
  ///
  /// In ru, this message translates to:
  /// **'Приложение не запустилось.\n\n{error}'**
  String startupFailed(String error);

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'…'**
  String get loading;

  /// No description provided for @requestFailed.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз.'**
  String get requestFailed;

  /// No description provided for @actionSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get actionSend;

  /// No description provided for @actionRecord.
  ///
  /// In ru, this message translates to:
  /// **'Записать'**
  String get actionRecord;

  /// No description provided for @actionLog.
  ///
  /// In ru, this message translates to:
  /// **'Записать'**
  String get actionLog;

  /// No description provided for @actionCheck.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get actionCheck;

  /// No description provided for @actionLocate.
  ///
  /// In ru, this message translates to:
  /// **'Найти'**
  String get actionLocate;

  /// No description provided for @actionGet.
  ///
  /// In ru, this message translates to:
  /// **'GET'**
  String get actionGet;

  /// No description provided for @actionPick.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get actionPick;

  /// No description provided for @actionSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Через 10 с'**
  String get actionSchedule;

  /// No description provided for @actionLoad.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить'**
  String get actionLoad;

  /// No description provided for @actionAsk.
  ///
  /// In ru, this message translates to:
  /// **'Спросить'**
  String get actionAsk;

  /// No description provided for @actionShare.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get actionShare;

  /// No description provided for @actionRun.
  ///
  /// In ru, this message translates to:
  /// **'Запустить'**
  String get actionRun;

  /// No description provided for @actionRemote.
  ///
  /// In ru, this message translates to:
  /// **'Сервер'**
  String get actionRemote;

  /// No description provided for @actionLocal.
  ///
  /// In ru, this message translates to:
  /// **'На устройстве'**
  String get actionLocal;

  /// No description provided for @actionTry.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get actionTry;

  /// No description provided for @analyticsHint.
  ///
  /// In ru, this message translates to:
  /// **'Отправляет demo_tap во все подключённые сервисы'**
  String get analyticsHint;

  /// No description provided for @biometricsHint.
  ///
  /// In ru, this message translates to:
  /// **'Проверка Face ID / Touch ID / отпечатка'**
  String get biometricsHint;

  /// No description provided for @biometricsReason.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что это вы'**
  String get biometricsReason;

  /// No description provided for @crashHint.
  ///
  /// In ru, this message translates to:
  /// **'Записывает тестовую обработанную ошибку'**
  String get crashHint;

  /// No description provided for @geoHint.
  ///
  /// In ru, this message translates to:
  /// **'Определяет текущее местоположение'**
  String get geoHint;

  /// No description provided for @httpHint.
  ///
  /// In ru, this message translates to:
  /// **'GET / на API_BASE_URL, результат в логе'**
  String get httpHint;

  /// No description provided for @llmHint.
  ///
  /// In ru, this message translates to:
  /// **'Спрашивает модель на сервере или на устройстве, ответ в логе'**
  String get llmHint;

  /// No description provided for @llmMissing.
  ///
  /// In ru, this message translates to:
  /// **'Задайте LLM_API_KEY или LLM_LOCAL_MODEL_URL'**
  String get llmMissing;

  /// No description provided for @loggerHint.
  ///
  /// In ru, this message translates to:
  /// **'Пишет строку в лог'**
  String get loggerHint;

  /// No description provided for @mediaHint.
  ///
  /// In ru, this message translates to:
  /// **'Выбирает до 3 фото из галереи'**
  String get mediaHint;

  /// No description provided for @notificationsHint.
  ///
  /// In ru, this message translates to:
  /// **'Планирует уведомление через 10 секунд'**
  String get notificationsHint;

  /// No description provided for @notificationsBody.
  ///
  /// In ru, this message translates to:
  /// **'Запланировано из демо'**
  String get notificationsBody;

  /// No description provided for @purchasesHint.
  ///
  /// In ru, this message translates to:
  /// **'Загружает PRODUCT_IDS и статус премиума'**
  String get purchasesHint;

  /// No description provided for @pushHint.
  ///
  /// In ru, this message translates to:
  /// **'Запрашивает разрешение, пишет токен в лог'**
  String get pushHint;

  /// No description provided for @reviewHint.
  ///
  /// In ru, this message translates to:
  /// **'Просит оценку (раз в 7 дней)'**
  String get reviewHint;

  /// No description provided for @shareHint.
  ///
  /// In ru, this message translates to:
  /// **'Делится ссылкой через системное меню'**
  String get shareHint;

  /// No description provided for @signInHint.
  ///
  /// In ru, this message translates to:
  /// **'Входит, начало токена пишет в лог'**
  String get signInHint;

  /// No description provided for @signInMissing.
  ///
  /// In ru, this message translates to:
  /// **'Нет провайдера (см. GOOGLE_SERVER_CLIENT_ID)'**
  String get signInMissing;

  /// No description provided for @socketHint.
  ///
  /// In ru, this message translates to:
  /// **'Отправляет сообщение на SOCKET_URL, ответ в логе'**
  String get socketHint;

  /// No description provided for @socketMissing.
  ///
  /// In ru, this message translates to:
  /// **'Задайте SOCKET_URL'**
  String get socketMissing;

  /// No description provided for @storageHint.
  ///
  /// In ru, this message translates to:
  /// **'Пишет и читает ключ в обоих хранилищах'**
  String get storageHint;

  /// No description provided for @stateIdle.
  ///
  /// In ru, this message translates to:
  /// **'RequestNotifier: ещё не запускался'**
  String get stateIdle;

  /// No description provided for @stateLoading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка… (было {previous})'**
  String stateLoading(String previous);

  /// No description provided for @stateRan.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Запущен {count} раз} few{Запущен {count} раза} other{Запущен {count} раз}}'**
  String stateRan(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
