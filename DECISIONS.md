# Decisões

- O MVP prioriza o reconhecimento da foto e um retorno com estado salvo.
- O enquadramento quadrado usa controles manuais. Um estilo com paleta
  reduzida, suavização e traços roda em isolate.
- Um único arquivo local contém ilustração e estado. A gravação troca o
  arquivo por rename após terminar, para evitar um save parcial.
- O app guarda a ilustração gerada, e a foto original fica na galeria.
- O MVP usa estado de tela do Flutter e um arquivo privado. Riverpod e SQLite
  podem entrar com a simulação ou múltiplos bichinhos.
- O APK de teste usa assinatura de depuração e o NDK 27.2 já disponível
  no ambiente. As dependências Android do MVP não compilam código C/C++.

## Regras para a simulação futura

- O crescimento avança durante ausências e nunca regride. A simulação usa
  instantes em UTC e separa o avanço por tempo do calendário local de rotinas.
- No ritmo normal, a janela de sono segue a hora local. No modo rápido, o sono
  segue o relógio virtual para que seja possível percorrer um ciclo completo.
- Voltar a hora do aparelho nunca gera tempo negativo ou repete um intervalo
  aplicado. Mudanças só de fuso não afetam a idade. Saltos anormais para a
  frente têm limite de avanço por atualização antes de lançar o motor.
- As fases se inspiram na espécie, com duração ajustada ao jogo.
- Uma futura exportação manual pode incluir a ilustração e o estado salvo.
  A foto original permanece na galeria.

## Galeria de adoção

- A galeria substitui a importação de foto. Os retratos vetoriais são
  desenhados pelo Flutter. As opções extras são coelho, capivara e raposa.
- Cada adoção guarda a espécie e os cuidados. Se o save contém uma
  ilustração da versão inicial, o app continua exibindo esse retrato.

## Vida no habitat

- Os retratos em papel recortado e os fundos receberam arquivos WebP
  separados. As animações transformam o personagem sobre o fundo estático.
- A evolução usa cuidados feitos pela pessoa durante o jogo. Dormir e
  acordar não contam para passar de fase.
- A faixa MP3 veio da pessoa usuária. A música é local, a 15% do volume do
  player, e não toca fora do app.
