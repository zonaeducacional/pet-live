// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// No description provided for @title.
  ///
  /// In pt, this message translates to:
  /// **'Retrato Pet'**
  String get title;

  /// No description provided for @welcome.
  ///
  /// In pt, this message translates to:
  /// **'Seu bichinho, em desenho'**
  String get welcome;

  /// No description provided for @intro.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma foto de um cão ou gato e prepare um cantinho para ele.'**
  String get intro;

  /// No description provided for @pick.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get pick;

  /// No description provided for @privacy.
  ///
  /// In pt, this message translates to:
  /// **'A ilustração e os cuidados ficam neste aparelho.'**
  String get privacy;

  /// No description provided for @crop.
  ///
  /// In pt, this message translates to:
  /// **'Enquadre seu bichinho'**
  String get crop;

  /// No description provided for @cropHelp.
  ///
  /// In pt, this message translates to:
  /// **'Aproxime e mova a foto para deixar o bichinho dentro do quadrado.'**
  String get cropHelp;

  /// No description provided for @zoom.
  ///
  /// In pt, this message translates to:
  /// **'Aproximação'**
  String get zoom;

  /// No description provided for @horizontal.
  ///
  /// In pt, this message translates to:
  /// **'Posição horizontal'**
  String get horizontal;

  /// No description provided for @vertical.
  ///
  /// In pt, this message translates to:
  /// **'Posição vertical'**
  String get vertical;

  /// No description provided for @make.
  ///
  /// In pt, this message translates to:
  /// **'Gerar desenho'**
  String get make;

  /// No description provided for @preview.
  ///
  /// In pt, this message translates to:
  /// **'Conheça seu bichinho'**
  String get preview;

  /// No description provided for @name.
  ///
  /// In pt, this message translates to:
  /// **'Nome do bichinho'**
  String get name;

  /// No description provided for @missingName.
  ///
  /// In pt, this message translates to:
  /// **'Digite um nome.'**
  String get missingName;

  /// No description provided for @dog.
  ///
  /// In pt, this message translates to:
  /// **'Cão'**
  String get dog;

  /// No description provided for @cat.
  ///
  /// In pt, this message translates to:
  /// **'Gato'**
  String get cat;

  /// No description provided for @arrive.
  ///
  /// In pt, this message translates to:
  /// **'Levar para o cantinho'**
  String get arrive;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Ajustar enquadramento'**
  String get edit;

  /// No description provided for @habitat.
  ///
  /// In pt, this message translates to:
  /// **'Cantinho da janela'**
  String get habitat;

  /// No description provided for @care.
  ///
  /// In pt, this message translates to:
  /// **'Fazer carinho'**
  String get care;

  /// No description provided for @cared.
  ///
  /// In pt, this message translates to:
  /// **'Carinho recebido!'**
  String get cared;

  /// No description provided for @lastCare.
  ///
  /// In pt, this message translates to:
  /// **'Último carinho em {date}, às {time}'**
  String lastCare(Object date, Object time);

  /// No description provided for @firstCare.
  ///
  /// In pt, this message translates to:
  /// **'Toque no bichinho para fazer carinho.'**
  String get firstCare;

  /// No description provided for @remove.
  ///
  /// In pt, this message translates to:
  /// **'Remover bichinho'**
  String get remove;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'A ilustração e os cuidados deste bichinho serão apagados do app.'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @photoError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir esta foto. Escolha outra.'**
  String get photoError;

  /// No description provided for @drawError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o desenho. Tente novamente.'**
  String get drawError;

  /// No description provided for @storageError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível acessar os dados do bichinho.'**
  String get storageError;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get retry;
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
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
