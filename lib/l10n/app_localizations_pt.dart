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
  String get welcome => 'Seu bichinho, em desenho';

  @override
  String get intro =>
      'Escolha uma foto de um cão ou gato e prepare um cantinho para ele.';

  @override
  String get pick => 'Escolher da galeria';

  @override
  String get privacy => 'A ilustração e os cuidados ficam neste aparelho.';

  @override
  String get crop => 'Enquadre seu bichinho';

  @override
  String get cropHelp =>
      'Aproxime e mova a foto para deixar o bichinho dentro do quadrado.';

  @override
  String get zoom => 'Aproximação';

  @override
  String get horizontal => 'Posição horizontal';

  @override
  String get vertical => 'Posição vertical';

  @override
  String get make => 'Gerar desenho';

  @override
  String get preview => 'Conheça seu bichinho';

  @override
  String get name => 'Nome do bichinho';

  @override
  String get missingName => 'Digite um nome.';

  @override
  String get dog => 'Cão';

  @override
  String get cat => 'Gato';

  @override
  String get arrive => 'Levar para o cantinho';

  @override
  String get edit => 'Ajustar enquadramento';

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
      'A ilustração e os cuidados deste bichinho serão apagados do app.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get photoError => 'Não foi possível abrir esta foto. Escolha outra.';

  @override
  String get drawError => 'Não foi possível gerar o desenho. Tente novamente.';

  @override
  String get storageError => 'Não foi possível acessar os dados do bichinho.';

  @override
  String get retry => 'Tentar novamente';
}
