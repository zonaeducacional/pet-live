// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get title => 'Pet Live';

  @override
  String get dedication =>
      'Pet Live é um presente de fim de ano para os meus alunos do 6º ano. 2026. Professor Sérgio Araújo.';

  @override
  String get caregiverName => 'Nome do cuidador';

  @override
  String get yourName => 'Seu nome (opcional)';

  @override
  String get saveName => 'Salvar nome';

  @override
  String caregiverGreeting(String name) {
    return 'Olá, $name!';
  }

  @override
  String get firstVisitTitle => 'Como posso chamar você?';

  @override
  String get firstVisitDescription =>
      'Se quiser, deixe seu nome para os bichinhos chamarem você.';

  @override
  String get skipCaregiver => 'Agora não';

  @override
  String petIntroduction(String pet) {
    return 'Olá! Eu sou $pet!';
  }

  @override
  String personalPetIntroduction(String caregiver, String pet) {
    return 'Olá, $caregiver! Eu sou $pet!';
  }

  @override
  String get petCareTitle => 'Como cuidar de mim';

  @override
  String get petCareFood =>
      '🥣 Quando eu estiver com fome, toque em Alimentar.';

  @override
  String get petCareCompany =>
      '💛 Toque em mim para fazer carinho ou escolha uma brincadeira quando eu quiser companhia.';

  @override
  String get petCareRest =>
      '😴 Quando eu estiver com sono, toque em Dormir. Depois de descansar, eu acordo sozinho.';

  @override
  String get letsGo => 'Vamos lá';

  @override
  String get revisitIntroduction => 'Sobre meu bichinho';

  @override
  String get dogIntroduction =>
      'Sou um Caramelo brasileiro. Moro num quintal e gosto de explorar cada cantinho.';

  @override
  String get catIntroduction =>
      'Sou um gato de casa. Meu cantinho favorito fica perto da janela, onde posso observar tudo e tirar um cochilo.';

  @override
  String get birdIntroduction =>
      'Sou um passarinho. Moro numa clareira entre árvores, onde gosto de cantar de manhã.';

  @override
  String get henIntroduction =>
      'Sou uma galinha. Moro num galinheiro e adoro ciscar pelo terreiro.';

  @override
  String get jaguarIntroduction =>
      'Sou uma onça-pintada. Moro na floresta brasileira, entre árvores altas e sombras frescas.';

  @override
  String get meerkatIntroduction =>
      'Sou um suricato. Moro no Kalahari e gosto de ficar de pé para ver o que acontece ao redor.';

  @override
  String get pandaIntroduction =>
      'Sou um panda. Moro num bosque de bambu e gosto de passar o tempo entre as folhas.';

  @override
  String get monkeyIntroduction =>
      'Sou um macaquinho. Moro na copa das árvores e adoro explorar os galhos.';

  @override
  String get rabbitIntroduction =>
      'Sou um coelho. Moro num prado e uso minhas orelhas compridas para escutar o que acontece por perto.';

  @override
  String get capybaraIntroduction =>
      'Sou uma capivara. Moro à beira da água no Pantanal e gosto de descansar perto da margem.';

  @override
  String get foxIntroduction =>
      'Sou uma raposa. Moro num bosque de folhas douradas, onde caminho de mansinho.';

  @override
  String get adoptPet => 'Adotar um bichinho';

  @override
  String get backToClearing => 'Voltar à clareira';

  @override
  String get myPets => 'Meus bichinhos';

  @override
  String get adoptAnother => 'Adotar outro bichinho';

  @override
  String get backToPets => 'Voltar aos meus bichinhos';

  @override
  String get welcome => 'Escolha seu bichinho';

  @override
  String get intro => 'Toque em um bichinho para adotá-lo.';

  @override
  String get preview => 'Conheça seu bichinho';

  @override
  String get name => 'Nome do bichinho';

  @override
  String get missingName => 'Digite um nome.';

  @override
  String get dog => 'Caramelo brasileiro';

  @override
  String get cat => 'Gato';

  @override
  String get arrive => 'Levar para o cantinho';

  @override
  String get edit => 'Voltar à galeria';

  @override
  String get habitat => 'Cantinho da janela';

  @override
  String get care => 'Fazer carinho';

  @override
  String get cared => 'Ficou feliz com o carinho!';

  @override
  String get wantsCompany => 'Quer companhia.';

  @override
  String get tired => 'Está com sono.';

  @override
  String get allWell => 'Tudo bem por aqui.';

  @override
  String get reminder => 'Lembrete diário';

  @override
  String get reminderOff => 'O lembrete diário está desligado.';

  @override
  String reminderOn(String time) {
    return 'Lembrete diário agendado para $time.';
  }

  @override
  String reminderApproximate(String time) {
    return 'Lembrete por volta de $time. O Android pode atrasar o aviso.';
  }

  @override
  String get reminderWhenNeeded =>
      'O aviso diário só aparece quando há bichinhos acordados precisando de cuidados.';

  @override
  String get allowExactReminder => 'Permitir horário exato';

  @override
  String get testReminderSound => 'Testar som';

  @override
  String get reminderTestPosted =>
      'Notificação de teste enviada. Se não ouviu, confira o som no Android.';

  @override
  String get reminderTestSilent =>
      'O Android está configurado para mostrar este aviso sem som.';

  @override
  String get reminderSoundSettings => 'Configurações';

  @override
  String get disableReminder => 'Desligar';

  @override
  String get chooseReminderTime => 'Escolher horário';

  @override
  String get reminderPermission =>
      'Permita as notificações do Pet Live para usar o lembrete.';

  @override
  String get reminderUnavailable => 'Não foi possível configurar o lembrete.';

  @override
  String get hungry => 'Está com fome.';

  @override
  String lastCare(Object date, Object time) {
    return 'Último carinho em $date, às $time';
  }

  @override
  String get firstCare =>
      'Toque para fazer carinho ou deslize para o bichinho seguir seu dedo.';

  @override
  String get remove => 'Remover bichinho';

  @override
  String get confirm =>
      'O bichinho e os cuidados salvos serão apagados deste aparelho.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get storageError => 'Não foi possível acessar os dados do bichinho.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get bird => 'Passarinho';

  @override
  String get hen => 'Galinha';

  @override
  String get jaguar => 'Onça';

  @override
  String get meerkat => 'Suricato';

  @override
  String get panda => 'Panda';

  @override
  String get monkey => 'Macaquinho';

  @override
  String get rabbit => 'Coelho';

  @override
  String get capybara => 'Capivara';

  @override
  String get fox => 'Raposa';

  @override
  String get feed => 'Alimentar';

  @override
  String get play => 'Brincar';

  @override
  String get sleep => 'Dormir';

  @override
  String get wake => 'Acordar';

  @override
  String get fed => 'Comeu e ficou satisfeito!';

  @override
  String get played => 'Hora da brincadeira!';

  @override
  String get sleeping => 'Descansando no cantinho.';

  @override
  String get awake => 'Acordou!';

  @override
  String get baby => 'Filhote';

  @override
  String get young => 'Jovem';

  @override
  String get adult => 'Adulto';

  @override
  String evolution(int points, int goal) {
    return '$points de $goal cuidados para evoluir';
  }

  @override
  String get grown => 'Chegou à fase adulta!';

  @override
  String levelUp(Object stage) {
    return 'Nova fase: $stage!';
  }

  @override
  String get backyard => 'Quintal brasileiro';

  @override
  String get woodland => 'Clareira entre árvores';

  @override
  String get coop => 'Quintal do galinheiro';

  @override
  String get rainforest => 'Floresta brasileira';

  @override
  String get kalahari => 'Clareira do Kalahari';

  @override
  String get bamboo => 'Bosque de bambu';

  @override
  String get canopy => 'Copa da floresta';

  @override
  String get meadow => 'Prado florido';

  @override
  String get wetland => 'Margem do Pantanal';

  @override
  String get autumn => 'Bosque de outono';

  @override
  String get musicOn => 'Ligar som';

  @override
  String get musicOff => 'Silenciar som';

  @override
  String get musicUnavailable => 'Música indisponível';

  @override
  String get fireflyGame => 'Vaga-lumes';

  @override
  String get toyGame => 'Brinquedo de papel';

  @override
  String get fireflyHelp => 'Toque nas cinco luzes que aparecem pelo cantinho.';

  @override
  String get toyHelp =>
      'Arraste o brinquedo até cada marca ou toque na marca para chamar o bichinho.';

  @override
  String get catchFirefly => 'Pegar vaga-lume';

  @override
  String get leadToy => 'Levar o brinquedo até a marca';

  @override
  String get paperToy => 'Brinquedo para arrastar';

  @override
  String get activityDone => 'Brincadeira concluída!';

  @override
  String get activityFinish => 'Voltar ao cantinho';

  @override
  String activityProgress(int count, int goal) {
    return '$count de $goal';
  }
}
