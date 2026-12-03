# Vida no Cantinho da Janela

- O bichinho respira enquanto acordado. Carinho, alimentação e
  brincadeira mostram reações diferentes e identificáveis por texto.
- É possível colocar para dormir e acordar. O estado persiste e, durante o
  sono, as três ações de cuidado ficam indisponíveis.
- Carinho, comida e brincadeira acrescentam um ponto até a fase adulta. O filhote
  chega à fase jovem com 5 pontos e à adulta com 15. A escala do retrato
  aumenta a cada fase, com indicador de progresso e feedback na transição.
- O app respeita movimento reduzido e mantém o feedback estático.
- Dados anteriores conservam nome, espécie, hora do carinho e retrato.
  Campos novos têm valores padrão. O APK funciona sem INTERNET.

- Cada espécie usa uma colagem de papel e uma imagem própria de habitat.
  O cenário fica parado enquanto o personagem se move.
- A faixa de fundo fornecida toca localmente em loop a 15% do volume do
  player. O botão da barra silencia a faixa e sair do app pausa a música.

## Brincadeiras no habitat (0.4)

- Acordado, o bichinho se desloca suavemente e o cenário tem pontos de luz
  em movimento. Deslizar pelo cenário faz o bichinho seguir o dedo. Durante
  o sono, os pontos somem e o retrato fica em repouso.
- Vaga-lumes apresenta cinco luzes em lugares diferentes, uma por vez. Cada
  toque conta uma vez e faz o bichinho reagir.
- Brinquedo de papel apresenta três marcas em sequência. O bichinho acompanha
  o brinquedo. Arrastar até a marca ou tocar nela avança a brincadeira.
- As atividades não têm cronômetro. Voltar pelo botão após terminar concede
  um ponto de brincadeira pelo fluxo de salvamento existente. Sair antes não
  altera o progresso. As atividades ficam indisponíveis durante o sono.
- Movimento reduzido desativa animações automáticas e mantém os gestos e o
  texto de progresso disponíveis.

## Sons dos bichinhos (0.4)

- Ao fazer carinho em um bichinho acordado, o jogo toca o som da espécie
  após salvar o cuidado. Os 11 sons são locais e distintos.
- Silenciar desliga a música e a vocalização. Sair do app interrompe o
  efeito em andamento. Cada efeito substitui o anterior quando necessário.

## Meus bichinhos (0.5)

- Depois da primeira adoção, abrir o app mostra a coleção salva. É possível
  abrir um bichinho ou adotar outro, inclusive da mesma espécie e com o
  mesmo nome.
- A seta, o botão Voltar do Android e “Voltar aos meus bichinhos” fecham o
  cantinho sem remover o bichinho nem perder os cuidados salvos.
- Cada bichinho tem seu próprio retrato, progresso e estado de repouso.
  Remover exige confirmação e afeta apenas o bichinho aberto.
- Um arquivo da versão anterior aparece como uma coleção com um bichinho e
  conserva todos os dados. A próxima gravação usa o formato de coleção.

## Clareira de abertura do Pet Live (0.6)

- O app abre na clareira com o título “Pet Live” e as 11 espécies. O nome
  também aparece no lançador do Android com a identidade instalada preservada.
- Tocar em um bichinho na clareira abre sua ficha de adoção. O botão de
  adoção também abre a galeria. Voltar da ficha retorna à tela de origem.
- Quem já tem bichinhos salvos abre “Meus bichinhos” a partir da clareira e
  pode voltar à abertura. Nome, retrato, cuidados e repouso permanecem salvos.

## Emoções e fome

- Carinho mostra um rosto feliz e uma mensagem. Alimentação mostra uma
  reação de satisfação e registra a última refeição do bichinho.
- Um bichinho acordado com fome exibe um potinho e um aviso escrito. O
  aviso aparece antes da primeira refeição e seis horas após cada refeição.
- A refeição é salva por bichinho, inclusive depois de fechar e reabrir.
  Bichinhos antigos sem horário de refeição iniciam sem uma refeição registrada.

## Protótipo Caramelo em 3D (0.7)

- No cantinho e nas brincadeiras, o Caramelo sem foto personalizada usa um
  modelo tridimensional de malhas com perspectiva e iluminação locais.
- Deslizar muda o ângulo de visão. Carinho move a cauda e inclina a cabeça,
  comida abaixa a cabeça, brincadeira mexe as patas, e dormir abaixa o corpo.
- Movimento reduzido pausa as animações automáticas; o gesto de girar e os
  textos de reação continuam disponíveis. Fotos de versões antigas permanecem.

## Todas as espécies em 3D e nome do cuidador (0.8)

- As 11 espécies usam modelos 3D próprios no cantinho e nas brincadeiras.
  Modelos giram por gesto e reagem a carinho, alimentação, brincadeira e
  sono. Fotos personalizadas continuam no cantinho de quem já as usa.
- O ícone de perfil abre um campo opcional para adicionar, editar ou limpar
  o nome do cuidador. Salvar o nome atualiza a saudação da clareira e o
  mantém ao reabrir o app, sem afetar a coleção.

## Rotina de cuidados (0.9)

- Cada bichinho demonstra fome seis horas após a última refeição, necessidade
  de companhia 24 horas após carinho ou brincadeira e sono após 12 horas
  acordado. Os intervalos são individuais e o progresso fica salvo.
- Dormir por oito horas faz o bichinho acordar automaticamente, inclusive se
  o app estiver fechado durante o descanso. Acordar manualmente continua
  disponível. Bichinhos antigos recebem datas de referência na primeira carga.
- “Meus bichinhos” resume as necessidades e permite alimentar, fazer carinho,
  brincar e colocar para dormir sem abrir o cantinho.
- O sino configura um horário local para um lembrete Android opcional. Se
  houver necessidades, o aparelho envia um aviso diário reunindo os bichinhos
  acordados que precisam de cuidado, conforme a permissão de notificações.

### Horário e teste do lembrete (0.9.1)

- O horário escolhido usa alarme exato quando o Android dá esse acesso.
  Sem acesso, o horário é aproximado e a tela do sino oferece a configuração.
- “Testar som” usa o mesmo canal do aviso diário, mesmo sem bichinhos que
  precisem de cuidados. A tela informa se o canal está silencioso ou bloqueado.

## Boas-vindas e apresentação (0.10)

- Ao abrir o app sem uma escolha de perfil anterior, o usuário pode salvar
  seu nome ou pular. A escolha é local e o perfil continua editável.
- Ao concluir uma adoção, o bichinho se apresenta em primeira pessoa com
  o seu nome, sua espécie, seu habitat e ações de cuidado. Se houver nome
  do cuidador, ele aparece na saudação.
- O ícone de informações do cantinho reabre a apresentação com o nome
  atual do cuidador.

### Fundo da abertura (0.10.1)

- A barra superior e o corpo da abertura usam verde-sálvia claro uniforme.
  A clareira ilustrada e as telas internas conservam suas cores.

### Dedicatória de fim de ano (0.10.2)

- A clareira, a coleção, a galeria, a prévia, o cantinho e os dois
  minijogos exibem a mesma dedicatória no rodapé: “Pet Live é um presente
  de fim de ano para os meus alunos do 6º ano. 2026. Professor Sérgio
  Araújo.”
- O rodapé respeita a área segura do Android e permite a quebra de linhas
  em telas estreitas. O conteúdo e os controles continuam acessíveis
  pela rolagem. Durante a digitação, o rodapé cede espaço ao teclado.
- A release v0.10.2 inclui a dedicatória nas notas e disponibiliza o APK
  Android atualizado para download público.
