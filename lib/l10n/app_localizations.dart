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
  /// **'Pet Live'**
  String get title;

  /// No description provided for @dedication.
  ///
  /// In pt, this message translates to:
  /// **'Pet Live é um presente de fim de ano para os meus alunos do 6º ano. 2026. Professor Sérgio Araújo.'**
  String get dedication;

  /// No description provided for @caregiverName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do cuidador'**
  String get caregiverName;

  /// No description provided for @yourName.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome (opcional)'**
  String get yourName;

  /// No description provided for @saveName.
  ///
  /// In pt, this message translates to:
  /// **'Salvar nome'**
  String get saveName;

  /// No description provided for @caregiverGreeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}!'**
  String caregiverGreeting(String name);

  /// No description provided for @firstVisitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como posso chamar você?'**
  String get firstVisitTitle;

  /// No description provided for @firstVisitDescription.
  ///
  /// In pt, this message translates to:
  /// **'Se quiser, deixe seu nome para os bichinhos chamarem você.'**
  String get firstVisitDescription;

  /// No description provided for @skipCaregiver.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get skipCaregiver;

  /// No description provided for @petIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Olá! Eu sou {pet}!'**
  String petIntroduction(String pet);

  /// No description provided for @personalPetIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {caregiver}! Eu sou {pet}!'**
  String personalPetIntroduction(String caregiver, String pet);

  /// No description provided for @petCareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como cuidar de mim'**
  String get petCareTitle;

  /// No description provided for @petCareFood.
  ///
  /// In pt, this message translates to:
  /// **'🥣 Quando eu estiver com fome, toque em Alimentar.'**
  String get petCareFood;

  /// No description provided for @petCareCompany.
  ///
  /// In pt, this message translates to:
  /// **'💛 Toque em mim para fazer carinho ou escolha uma brincadeira quando eu quiser companhia.'**
  String get petCareCompany;

  /// No description provided for @petCareRest.
  ///
  /// In pt, this message translates to:
  /// **'😴 Quando eu estiver com sono, toque em Dormir. Depois de descansar, eu acordo sozinho.'**
  String get petCareRest;

  /// No description provided for @letsGo.
  ///
  /// In pt, this message translates to:
  /// **'Vamos lá'**
  String get letsGo;

  /// No description provided for @revisitIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sobre meu bichinho'**
  String get revisitIntroduction;

  /// No description provided for @dogIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um Caramelo brasileiro. Moro num quintal e gosto de explorar cada cantinho.'**
  String get dogIntroduction;

  /// No description provided for @catIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um gato de casa. Meu cantinho favorito fica perto da janela, onde posso observar tudo e tirar um cochilo.'**
  String get catIntroduction;

  /// No description provided for @birdIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um passarinho. Moro numa clareira entre árvores, onde gosto de cantar de manhã.'**
  String get birdIntroduction;

  /// No description provided for @henIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou uma galinha. Moro num galinheiro e adoro ciscar pelo terreiro.'**
  String get henIntroduction;

  /// No description provided for @jaguarIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou uma onça-pintada. Moro na floresta brasileira, entre árvores altas e sombras frescas.'**
  String get jaguarIntroduction;

  /// No description provided for @meerkatIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um suricato. Moro no Kalahari e gosto de ficar de pé para ver o que acontece ao redor.'**
  String get meerkatIntroduction;

  /// No description provided for @pandaIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um panda. Moro num bosque de bambu e gosto de passar o tempo entre as folhas.'**
  String get pandaIntroduction;

  /// No description provided for @monkeyIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um macaquinho. Moro na copa das árvores e adoro explorar os galhos.'**
  String get monkeyIntroduction;

  /// No description provided for @rabbitIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou um coelho. Moro num prado e uso minhas orelhas compridas para escutar o que acontece por perto.'**
  String get rabbitIntroduction;

  /// No description provided for @capybaraIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou uma capivara. Moro à beira da água no Pantanal e gosto de descansar perto da margem.'**
  String get capybaraIntroduction;

  /// No description provided for @foxIntroduction.
  ///
  /// In pt, this message translates to:
  /// **'Sou uma raposa. Moro num bosque de folhas douradas, onde caminho de mansinho.'**
  String get foxIntroduction;

  /// No description provided for @adoptPet.
  ///
  /// In pt, this message translates to:
  /// **'Adotar um bichinho'**
  String get adoptPet;

  /// No description provided for @backToClearing.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à clareira'**
  String get backToClearing;

  /// No description provided for @myPets.
  ///
  /// In pt, this message translates to:
  /// **'Meus bichinhos'**
  String get myPets;

  /// No description provided for @adoptAnother.
  ///
  /// In pt, this message translates to:
  /// **'Adotar outro bichinho'**
  String get adoptAnother;

  /// No description provided for @backToPets.
  ///
  /// In pt, this message translates to:
  /// **'Voltar aos meus bichinhos'**
  String get backToPets;

  /// No description provided for @welcome.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seu bichinho'**
  String get welcome;

  /// No description provided for @intro.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um bichinho para adotá-lo.'**
  String get intro;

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
  /// **'Caramelo brasileiro'**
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
  /// **'Voltar à galeria'**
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
  /// **'Ficou feliz com o carinho!'**
  String get cared;

  /// No description provided for @wantsCompany.
  ///
  /// In pt, this message translates to:
  /// **'Quer companhia.'**
  String get wantsCompany;

  /// No description provided for @tired.
  ///
  /// In pt, this message translates to:
  /// **'Está com sono.'**
  String get tired;

  /// No description provided for @allWell.
  ///
  /// In pt, this message translates to:
  /// **'Tudo bem por aqui.'**
  String get allWell;

  /// No description provided for @reminder.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário'**
  String get reminder;

  /// No description provided for @reminderOff.
  ///
  /// In pt, this message translates to:
  /// **'O lembrete diário está desligado.'**
  String get reminderOff;

  /// No description provided for @reminderOn.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário agendado para {time}.'**
  String reminderOn(String time);

  /// No description provided for @reminderApproximate.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete por volta de {time}. O Android pode atrasar o aviso.'**
  String reminderApproximate(String time);

  /// No description provided for @reminderWhenNeeded.
  ///
  /// In pt, this message translates to:
  /// **'O aviso diário só aparece quando há bichinhos acordados precisando de cuidados.'**
  String get reminderWhenNeeded;

  /// No description provided for @allowExactReminder.
  ///
  /// In pt, this message translates to:
  /// **'Permitir horário exato'**
  String get allowExactReminder;

  /// No description provided for @testReminderSound.
  ///
  /// In pt, this message translates to:
  /// **'Testar som'**
  String get testReminderSound;

  /// No description provided for @reminderTestPosted.
  ///
  /// In pt, this message translates to:
  /// **'Notificação de teste enviada. Se não ouviu, confira o som no Android.'**
  String get reminderTestPosted;

  /// No description provided for @reminderTestSilent.
  ///
  /// In pt, this message translates to:
  /// **'O Android está configurado para mostrar este aviso sem som.'**
  String get reminderTestSilent;

  /// No description provided for @reminderSoundSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get reminderSoundSettings;

  /// No description provided for @disableReminder.
  ///
  /// In pt, this message translates to:
  /// **'Desligar'**
  String get disableReminder;

  /// No description provided for @chooseReminderTime.
  ///
  /// In pt, this message translates to:
  /// **'Escolher horário'**
  String get chooseReminderTime;

  /// No description provided for @reminderPermission.
  ///
  /// In pt, this message translates to:
  /// **'Permita as notificações do Pet Live para usar o lembrete.'**
  String get reminderPermission;

  /// No description provided for @reminderUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível configurar o lembrete.'**
  String get reminderUnavailable;

  /// No description provided for @hungry.
  ///
  /// In pt, this message translates to:
  /// **'Está com fome.'**
  String get hungry;

  /// No description provided for @lastCare.
  ///
  /// In pt, this message translates to:
  /// **'Último carinho em {date}, às {time}'**
  String lastCare(Object date, Object time);

  /// No description provided for @firstCare.
  ///
  /// In pt, this message translates to:
  /// **'Toque para fazer carinho ou deslize para o bichinho seguir seu dedo.'**
  String get firstCare;

  /// No description provided for @remove.
  ///
  /// In pt, this message translates to:
  /// **'Remover bichinho'**
  String get remove;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'O bichinho e os cuidados salvos serão apagados deste aparelho.'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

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

  /// No description provided for @bird.
  ///
  /// In pt, this message translates to:
  /// **'Passarinho'**
  String get bird;

  /// No description provided for @hen.
  ///
  /// In pt, this message translates to:
  /// **'Galinha'**
  String get hen;

  /// No description provided for @jaguar.
  ///
  /// In pt, this message translates to:
  /// **'Onça'**
  String get jaguar;

  /// No description provided for @meerkat.
  ///
  /// In pt, this message translates to:
  /// **'Suricato'**
  String get meerkat;

  /// No description provided for @panda.
  ///
  /// In pt, this message translates to:
  /// **'Panda'**
  String get panda;

  /// No description provided for @monkey.
  ///
  /// In pt, this message translates to:
  /// **'Macaquinho'**
  String get monkey;

  /// No description provided for @rabbit.
  ///
  /// In pt, this message translates to:
  /// **'Coelho'**
  String get rabbit;

  /// No description provided for @capybara.
  ///
  /// In pt, this message translates to:
  /// **'Capivara'**
  String get capybara;

  /// No description provided for @fox.
  ///
  /// In pt, this message translates to:
  /// **'Raposa'**
  String get fox;

  /// No description provided for @feed.
  ///
  /// In pt, this message translates to:
  /// **'Alimentar'**
  String get feed;

  /// No description provided for @play.
  ///
  /// In pt, this message translates to:
  /// **'Brincar'**
  String get play;

  /// No description provided for @sleep.
  ///
  /// In pt, this message translates to:
  /// **'Dormir'**
  String get sleep;

  /// No description provided for @wake.
  ///
  /// In pt, this message translates to:
  /// **'Acordar'**
  String get wake;

  /// No description provided for @fed.
  ///
  /// In pt, this message translates to:
  /// **'Comeu e ficou satisfeito!'**
  String get fed;

  /// No description provided for @played.
  ///
  /// In pt, this message translates to:
  /// **'Hora da brincadeira!'**
  String get played;

  /// No description provided for @sleeping.
  ///
  /// In pt, this message translates to:
  /// **'Descansando no cantinho.'**
  String get sleeping;

  /// No description provided for @awake.
  ///
  /// In pt, this message translates to:
  /// **'Acordou!'**
  String get awake;

  /// No description provided for @baby.
  ///
  /// In pt, this message translates to:
  /// **'Filhote'**
  String get baby;

  /// No description provided for @young.
  ///
  /// In pt, this message translates to:
  /// **'Jovem'**
  String get young;

  /// No description provided for @adult.
  ///
  /// In pt, this message translates to:
  /// **'Adulto'**
  String get adult;

  /// No description provided for @evolution.
  ///
  /// In pt, this message translates to:
  /// **'{points} de {goal} cuidados para evoluir'**
  String evolution(int points, int goal);

  /// No description provided for @grown.
  ///
  /// In pt, this message translates to:
  /// **'Chegou à fase adulta!'**
  String get grown;

  /// No description provided for @levelUp.
  ///
  /// In pt, this message translates to:
  /// **'Nova fase: {stage}!'**
  String levelUp(Object stage);

  /// No description provided for @backyard.
  ///
  /// In pt, this message translates to:
  /// **'Quintal brasileiro'**
  String get backyard;

  /// No description provided for @woodland.
  ///
  /// In pt, this message translates to:
  /// **'Clareira entre árvores'**
  String get woodland;

  /// No description provided for @coop.
  ///
  /// In pt, this message translates to:
  /// **'Quintal do galinheiro'**
  String get coop;

  /// No description provided for @rainforest.
  ///
  /// In pt, this message translates to:
  /// **'Floresta brasileira'**
  String get rainforest;

  /// No description provided for @kalahari.
  ///
  /// In pt, this message translates to:
  /// **'Clareira do Kalahari'**
  String get kalahari;

  /// No description provided for @bamboo.
  ///
  /// In pt, this message translates to:
  /// **'Bosque de bambu'**
  String get bamboo;

  /// No description provided for @canopy.
  ///
  /// In pt, this message translates to:
  /// **'Copa da floresta'**
  String get canopy;

  /// No description provided for @meadow.
  ///
  /// In pt, this message translates to:
  /// **'Prado florido'**
  String get meadow;

  /// No description provided for @wetland.
  ///
  /// In pt, this message translates to:
  /// **'Margem do Pantanal'**
  String get wetland;

  /// No description provided for @autumn.
  ///
  /// In pt, this message translates to:
  /// **'Bosque de outono'**
  String get autumn;

  /// No description provided for @musicOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligar som'**
  String get musicOn;

  /// No description provided for @musicOff.
  ///
  /// In pt, this message translates to:
  /// **'Silenciar som'**
  String get musicOff;

  /// No description provided for @musicUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Música indisponível'**
  String get musicUnavailable;

  /// No description provided for @fireflyGame.
  ///
  /// In pt, this message translates to:
  /// **'Vaga-lumes'**
  String get fireflyGame;

  /// No description provided for @toyGame.
  ///
  /// In pt, this message translates to:
  /// **'Brinquedo de papel'**
  String get toyGame;

  /// No description provided for @fireflyHelp.
  ///
  /// In pt, this message translates to:
  /// **'Toque nas cinco luzes que aparecem pelo cantinho.'**
  String get fireflyHelp;

  /// No description provided for @toyHelp.
  ///
  /// In pt, this message translates to:
  /// **'Arraste o brinquedo até cada marca ou toque na marca para chamar o bichinho.'**
  String get toyHelp;

  /// No description provided for @catchFirefly.
  ///
  /// In pt, this message translates to:
  /// **'Pegar vaga-lume'**
  String get catchFirefly;

  /// No description provided for @leadToy.
  ///
  /// In pt, this message translates to:
  /// **'Levar o brinquedo até a marca'**
  String get leadToy;

  /// No description provided for @paperToy.
  ///
  /// In pt, this message translates to:
  /// **'Brinquedo para arrastar'**
  String get paperToy;

  /// No description provided for @activityDone.
  ///
  /// In pt, this message translates to:
  /// **'Brincadeira concluída!'**
  String get activityDone;

  /// No description provided for @activityFinish.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao cantinho'**
  String get activityFinish;

  /// No description provided for @activityProgress.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {goal}'**
  String activityProgress(int count, int goal);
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
