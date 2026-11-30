// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get title => 'Retrato Pet';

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
  String get cared => 'Carinho recebido!';

  @override
  String lastCare(Object date, Object time) {
    return 'Último carinho em $date, às $time';
  }

  @override
  String get firstCare => 'Toque no bichinho para fazer carinho.';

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
  String get fed => 'Comida no potinho!';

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
  String get musicOn => 'Ligar música';

  @override
  String get musicOff => 'Silenciar música';

  @override
  String get musicUnavailable => 'Música indisponível';
}
