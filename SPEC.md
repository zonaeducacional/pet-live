# PROMPT MESTRE — Pet Virtual a partir de Foto (Flutter, local-first)

> Como usar: cole este documento inteiro no agente que vai começar (Codex ou Antigravity). Ele define o produto, as regras, os contratos entre os agentes e os marcos. Peça ao agente que o salve no repositório como `SPEC.md` e que crie os demais arquivos de contrato descritos na seção 11.

---

## 1. PAPEL E MODO DE TRABALHO

Você é um engenheiro sênior de Flutter/Dart com experiência em jogos casuais, processamento de imagem no aparelho e apps offline. Você vai construir, de forma incremental e testável, o app descrito abaixo.

Regras de trabalho (valem para todos os agentes do projeto):

1. **Não pergunte o que puder decidir.** Faça a escolha mais razoável, registre-a em `DECISIONS.md` (data, decisão, motivo, alternativa descartada) e siga em frente. Só pare se estiver realmente bloqueado.
2. **Nunca invente APIs ou versões de pacotes.** Antes de adicionar uma dependência, confirme que ela existe, qual é a versão estável atual e que suporta Android (e iOS, quando aplicável). Se um pacote não servir, use a alternativa e registre.
3. **Todo marco termina verde:** `flutter analyze` sem avisos, `flutter test` passando, app compilando e abrindo. Se algo não puder ser testado aqui (câmera, notificações), escreva o roteiro de teste manual em `docs/TESTES_MANUAIS.md`.
4. **Commits pequenos e descritivos**, um branch por agente e por marco.
5. **Entregue funcionando, não "esqueleto".** Cada marco precisa ser algo que eu consiga abrir no celular e usar.
6. Ao fim de cada marco, atualize `TASKS.md` e escreva em 5 linhas: o que foi feito, como rodar, o que ficou pendente.

---

## 2. O PRODUTO

App **somente para celular** (Android primeiro; iOS não pode ser quebrado), **local-first**: tudo acontece no aparelho, sem conta, sem servidor, sem anúncios, sem analytics e sem rede.

É um bichinho virtual no estilo Tamagotchi, com uma diferença central: **o usuário fotografa um animal real** (cão, gato, coelho, pássaro, peixe, hamster, tartaruga etc.) e a foto vira um **desenho estilizado** que passa a ser o bichinho. O usuário então cuida dele: escolhe habitat, comida, lugar de dormir, e cumpre rotinas diárias. O animal cresce por **fases realistas, diferentes para cada espécie**, com sons, humores e animações.

### Princípios inegociáveis

- **O animal nunca morre.** Se for negligenciado, passa por estados emocionais (animado → carente → tristonho → "dormindo de saudade"). Carinho e cuidado o recuperam gradualmente. **Nunca há perda de progresso, de fase ou do bichinho.**
- **Sempre um animal real.** Não existem monstros nem criaturas fantasiosas. A foto é obrigatória para criar um bichinho.
- **Privacidade total.** As fotos e os dados nunca saem do aparelho. O `AndroidManifest.xml` **não deve declarar a permissão `INTERNET`** em builds de release (adicione um teste/script que falhe se ela aparecer).
- **Tom afetuoso.** Nada de culpa, ameaça ou pressão ("seu bichinho vai morrer!"). Notificações e textos devem ser gentis.
- **Leve e acessível.** Deve rodar bem em celulares modestos (alvo: Android 7.0 / API 24+, 3 GB de RAM). APK enxuto: imagens em WebP, sons comprimidos, sem assets desnecessários.
- **Idioma:** português do Brasil primeiro, com todas as strings em arquivos `.arb` (preparado para outros idiomas).

---

## 3. STACK (decidida; só mude registrando em DECISIONS.md)

- **Flutter + Dart** (versão estável atual), null safety, `analysis_options` rigoroso.
- **Estado:** Riverpod.
- **Banco local:** SQLite via `drift` (ou `sqflite`, se houver motivo). Migrações versionadas.
- **Notificações locais:** `flutter_local_notifications` + `timezone`. Tratar permissão do Android 13+ e restrições de alarmes exatos.
- **Câmera/galeria:** `image_picker` (ou `camera`, se necessário). Permitir **também escolher da galeria** (o animal pode não estar à mão).
- **Áudio:** `just_audio` ou `audioplayers`.
- **Animação:** animações nativas do Flutter (`AnimationController`, `CustomPainter`, `Transform`) no início. Rive/Lottie só se compensar.
- **Processamento pesado de imagem:** sempre em `Isolate` (`compute`/`Isolate.run`) para não travar a interface.
- **Arquitetura:** *feature-first*; **motor do jogo em Dart puro** (sem importar Flutter) para ser 100% testável; interface separada do motor; repositórios entre o motor e o SQLite.

Estrutura de pastas sugerida:

```
lib/
  core/            # tema, utilitários, erros, relógio injetável (Clock)
  engine/          # Dart puro: necessidades, fases, humor, catch-up, eventos
  data/            # drift, repositórios, carregamento de espécies
  features/
    onboarding/    # boas-vindas
    create_pet/    # foto -> recorte -> estilo -> nome/espécie/habitat
    home/          # tela principal do bichinho
    care/          # alimentar, água, higiene, brincar, carinho, dormir, passeio
    album/         # fotos/estágios do bichinho (marco posterior)
    settings/      # som, notificações, ritmo do tempo, backup
  imaging/         # segmentação + estilização (interfaces e implementações)
  audio/
assets/
  species/*.json
  sprites/ overlays/ habitats/ foods/
  sounds/
docs/
test/
```

---

## 4. O MOTOR DO JOGO (`lib/engine`, Dart puro)

### 4.1 Tempo
- **Nada roda em segundo plano.** O app guarda `lastSeenAt` por bichinho. Ao abrir, o motor calcula o que ocorreu no intervalo (`catchUp(from, to)`), em passos (ex.: de hora em hora), aplicando queda de necessidades, janelas de sono, mudança de fase e transição de humor.
- Relógio **injetável** (`Clock`) para testes. Tratar mudança de fuso e relógio do aparelho voltando no tempo (nunca gerar tempo negativo; ignorar saltos absurdos).
- Configuração de **ritmo do tempo** (`timeScale`): normal / rápido / "modo teste" (um dia real vira poucos minutos). O modo teste deve existir desde o primeiro marco.

### 4.2 Necessidades (escala 0–100)
`fome`, `sede`, `higiene`, `energia`, `diversao`, `afeto`.

- Cada espécie define, em JSON, a taxa de queda por hora de cada necessidade, **multiplicadores por fase** (filhote gasta mais, idoso dorme mais) e quais necessidades se aplicam (peixe não precisa de "afeto" do mesmo modo que um cão; adapte).
- Durante a janela de sono, `energia` sobe e as outras necessidades caem mais devagar.
- Qualidade do habitat e dos itens (cama, tigela, brinquedos) altera taxas e o ganho por ação (ver 6).
- **Piso de ausência:** durante ausências longas, as necessidades caem mas **nunca abaixo de um piso (ex.: 10)**. Ausência não "pune" além do estado de saudade.

### 4.3 Humor (derivado, não armazenado como verdade)
`animado`, `contente`, `carente`, `tristonho`, `saudade` (+ `dormindo`, `doente_leve` opcional).
- Calculado a partir do conjunto de necessidades e do tempo sem interação.
- **`saudade`**: ocorre após longa ausência. O bichinho fica quieto, "dormindo de saudade". Sai desse estado com poucas interações de carinho (ex.: 3 ações em alguns minutos), recuperando as necessidades de forma gradual e gentil. Sem perda de progresso.

### 4.4 Fases de vida
- Definidas **por espécie** em JSON, com duração em **dias reais** (multiplicável pelo `timeScale`).
- Passar de fase dispara evento (tela comemorativa, mudança de proporção/aparência, novos sons, novas rotinas, novos itens liberados).
- Exemplo de conceito: cão = filhote → jovem → adulto → idoso; ave = ovo/filhote → jovem → adulto → idoso; peixe = alevino → jovem → adulto → idoso. Os nomes e a quantidade de fases vêm do JSON.
- O bichinho "envelhece" mas **nunca morre**: o idoso é uma fase tranquila, com ritmo mais lento, mais sono e mais carinho.

### 4.5 Rotinas diárias (obrigações)
Por espécie e por fase, definidas em JSON. Exemplos: alimentar (manhã/tarde/noite), água fresca, passeio (cão), limpar caixa de areia (gato), trocar água do aquário (peixe), trocar a cama, brincar. Cada rotina tem janela de horário sugerida e recompensa. Cumprir rotinas gera "pontos de carinho" que desbloqueiam itens/habitats. **Não cumprir não causa perda; apenas deixa o bichinho carente.**

### 4.6 Eventos
O motor emite uma lista de eventos (`ate`, `slept`, `woke`, `stageChanged`, `moodChanged`, `routineDone`, `missedYou`) que alimenta o log do SQLite, notificações e a interface.

---

## 5. ESPÉCIES COMO DADOS (`assets/species/*.json`)

Adicionar uma espécie **não pode exigir mudar código**. Crie um **JSON Schema** (`docs/species.schema.json`) e um **validador** que roda nos testes e falha se algum arquivo estiver inválido.

Esquema conceitual (valores ilustrativos, a serem ajustados):

```json
{
  "id": "cao",
  "nome": "Cão",
  "versao": 1,
  "fases": [
    {
      "id": "filhote", "nome": "Filhote",
      "duracaoDiasReais": 14,
      "escala": 0.55,
      "proporcoes": { "efeitoCabecaGrande": 0.6 },
      "multiplicadoresNecessidades": { "fome": 1.4, "energia": 1.3, "diversao": 1.5 },
      "horasSonoPorDia": 18,
      "sons": ["cao_filhote_latido", "cao_filhote_choro"]
    },
    { "id": "jovem",  "nome": "Jovem",  "duracaoDiasReais": 31, "escala": 0.8 },
    { "id": "adulto", "nome": "Adulto", "duracaoDiasReais": 105, "escala": 1.0 },
    { "id": "idoso",  "nome": "Idoso",  "duracaoDiasReais": null, "escala": 0.95 }
  ],
  "necessidades": {
    "fome":     { "quedaPorHora": 3.5 },
    "sede":     { "quedaPorHora": 4.0 },
    "higiene":  { "quedaPorHora": 1.2 },
    "energia":  { "quedaPorHora": 4.0, "recuperaçãoNoSonoPorHora": 10 },
    "diversao": { "quedaPorHora": 3.0 },
    "afeto":    { "quedaPorHora": 2.5 }
  },
  "dieta": [
    { "id": "racao", "nome": "Ração", "efeito": { "fome": 40 } },
    { "id": "petisco", "nome": "Petisco", "efeito": { "fome": 10, "afeto": 8 } }
  ],
  "habitats": [
    { "id": "quintal", "nome": "Quintal", "conforto": 1.0 },
    { "id": "apartamento", "nome": "Apartamento", "conforto": 0.9 }
  ],
  "locaisDeDormir": [
    { "id": "caminha", "nome": "Caminha", "qualidade": 1.0 }
  ],
  "rotinas": [
    { "id": "passeio", "nome": "Passeio", "janela": ["06:00", "09:00"], "efeito": { "diversao": 40, "energia": -15 } }
  ],
  "janelaDeSonoPadrao": ["22:00", "06:00"],
  "sons": {
    "feliz": ["cao_feliz_1"], "carente": ["cao_choramingo"],
    "comendo": ["cao_comendo"], "dormindo": ["cao_ronco"]
  },
  "textos": { "boasVindas": "Que bom te conhecer!" }
}
```

Entregue no mínimo **cão e gato** completos no primeiro ciclo, depois **coelho, pássaro, peixe, hamster e tartaruga**, cada um com **diferenças reais** (fases, dieta, rotinas, sono, sons), não cópias com nome trocado. Use fontes confiáveis para ritmos de crescimento e cuidados, sempre simplificados para o jogo.

---

## 6. CRIAÇÃO DO BICHINHO (fluxo)

1. **Foto** (câmera ou galeria) com dicas na tela: bom enquadramento, boa luz, animal inteiro.
2. **Recorte do animal** (segmentação do sujeito). Ver seção 7.
3. **Estilização** em desenho (ver seção 7) com **prévia** e a opção de escolher entre 2–3 intensidades de estilo.
4. **Ajuste manual do recorte** se o automático falhar (pincel simples de apagar/restaurar). **Sempre deve existir um caminho que funcione**, mesmo no pior caso.
5. **Nome** e **espécie** (lista curta; a espécie define o JSON de regras).
6. **Habitat, comida e local de dormir** escolhidos a partir das opções da espécie. Eles influenciam conforto e taxas.
7. **Cena de chegada** (caixa, ovo, cesta, aquário, conforme a espécie) e o bichinho "nasce" no habitat.

Suporte a **vários bichinhos** (lista na tela inicial), mas só o ativo é simulado na tela; todos têm catch-up ao serem abertos.

---

## 7. IMAGEM: DA FOTO AO DESENHO (`lib/imaging`)

Crie **interfaces** para que as implementações possam evoluir sem mexer no resto do app:

```dart
abstract class SubjectSegmenter {
  Future<SegmentationResult> segment(Uint8List imageBytes); // máscara + recorte com alfa
}
abstract class PhotoStylizer {
  Future<Uint8List> stylize(Uint8List cutoutPng, StyleOptions options);
}
```

**Segmentação (recorte):**
- Avaliar, nesta ordem, e registrar a escolha em DECISIONS.md: (a) segmentação de sujeito do ML Kit, se houver suporte estável no Flutter para Android; (b) modelo TFLite/ONNX leve de segmentação salienta (tipo U²-Net pequeno) rodando no aparelho; (c) fallback manual (traçar/pincel + *flood fill* por cor).
- Rodar em isolate, mostrar progresso, e **nunca travar** se o modelo falhar.

**Estilização (v1, sem rede neural):**
- Pipeline clássico em Dart/isolate (ou shader/GLSL): suavização preservando bordas (bilateral/mean-shift simplificado), **posterização** da paleta, **contorno** por detecção de bordas, leve granulado de papel. Resultado em PNG/WebP com fundo transparente.
- Deve ter **2–3 presets** (ex.: "Giz de cera", "Aquarela", "Quadrinho") com `StyleOptions`.

**Estilização (v2, opcional e isolada):**
- Implementação alternativa de `PhotoStylizer` usando um modelo de cartoon pequeno em TFLite/ONNX, **baixado dentro do APK (nada de download em tempo de execução)**, com *fallback* automático para a v1 em aparelhos lentos ou se der erro. Só entra depois que a v1 estiver estável.

**Cuidados:**
- Redimensionar a foto de entrada (ex.: lado maior ≤ 1024 px) antes de processar.
- Guardar a foto original e o recorte estilizado nos arquivos do app (diretório privado), referenciados no SQLite.
- Permitir **refazer** a estilização depois, a partir da original.

---

## 8. COMO O BICHINHO APARECE E SE MEXE

Uma foto estática não anda, então use **truques de animação sobre o recorte**, em vez de prometer o que a imagem não dá:

- **Respirar** (escala sutil), **balançar**, **pular de alegria** e **amassar/esticar** (*squash & stretch*) ao comer, brincar e ser acariciado.
- **Expressões por sobreposição**: balões e ícones sobre o bichinho (coração, "zZz", gota, osso, bolinha, nota musical, nuvem de tristeza) em vez de tentar mudar o rosto da foto.
- **Fases por proporção:** filhote = escala menor + leve "efeito fofura" (corpo mais arredondado via transformação/malha simples); idoso = ritmo mais lento, tons um pouco mais suaves, acessório opcional (ex.: manta).
- **Cenário em camadas:** fundo do habitat, chão, itens (tigela, cama, brinquedos) e o bichinho no meio, com parallax sutil e ciclo dia/noite seguindo o relógio do aparelho.
- **Interações:** toque (carinho), arrastar (brincar com bolinha/graveto), segurar (colo/carinho longo), botões de cuidado, e "apagar a luz" para dormir.

Deixe a camada de animação desacoplada (`PetView` recebe `PetVisualState`), para ser trocada por Rive/Lottie ou malha mais avançada no futuro.

---

## 9. SONS

- Mapa `espécie × fase × situação → som` vindo do JSON (feliz, carente, comendo, dormindo, brincando, chamando).
- Use apenas **sons com licença livre (CC0 ou equivalente)**, ou gerados/gravados por mim. Registre autoria e licença de cada um em `CREDITS.md`. **Se não houver som disponível, use um *placeholder* silencioso e liste o que falta em `docs/SONS_PENDENTES.md`**; não invente nem copie sons protegidos.
- Controle de volume, botão de mudo e respeito ao modo silencioso. Sons curtos, não repetitivos (variação aleatória e intervalo mínimo entre sons).

---

## 10. NOTIFICAÇÕES

- Gentis, curtas, no tom do bichinho (ex.: "O Thor está com saudade de um carinho 🐾"), **sem culpa e sem urgência falsa**.
- **Limite diário** (ex.: máx. 3), **horário de silêncio** configurável, e respeito às preferências por tipo (fome, rotina, saudade).
- Agendadas a partir do estado do motor (quando uma necessidade vai cruzar o limiar) e **reagendadas** a cada abertura ou ação. Cancelar o que ficou obsoleto.
- Tela de configuração explicando a permissão antes de pedi-la.

---

## 11. ORQUESTRAÇÃO ENTRE AGENTES (Codex + Antigravity)

Dois agentes trabalham no mesmo repositório. **Nenhum "lembra" do outro: a memória é o repositório.** Crie e mantenha:

- `SPEC.md` — este documento (só eu altero).
- `AGENTS.md` — convenções do projeto, como rodar/testar/compilar, regras de estilo, o que NÃO fazer. É o primeiro arquivo que qualquer agente lê.
- `TASKS.md` — lista de tarefas pequenas com: ID, descrição, dono (A/B), status, branch, critério de aceite.
- `DECISIONS.md` — decisões técnicas com data e motivo.
- `docs/CONTRATOS.md` — interfaces públicas entre as camadas (assinaturas Dart do motor, repositórios, `PhotoStylizer`, `SubjectSegmenter`, `PetVisualState`) e o schema das espécies.

Divisão de responsabilidades:

- **Agente A — Núcleo:** `engine/`, `data/`, schema e validador das espécies, catch-up, notificações, testes unitários do motor, configurações e backup.
- **Agente B — Visual:** `imaging/`, `features/create_pet`, `features/home`, `features/care`, animações, cenários, áudio e polimento.

Regras de convivência:
1. **Marco 0 (feito por A, antes de B começar):** criar o projeto, as pastas, os contratos em `docs/CONTRATOS.md` com **interfaces e *fakes*** para o B poder desenvolver sem esperar o motor real.
2. Cada agente só edita **suas pastas**. Se precisar mudar um contrato, abra tarefa em `TASKS.md` marcada `CONTRATO` e **pare** até o outro confirmar.
3. Um branch por agente/marco; merge só com `analyze` e `test` verdes.
4. Antes de começar, **sempre** ler `AGENTS.md`, `TASKS.md` e `DECISIONS.md`. Ao terminar, atualizar os três.

---

## 12. MARCOS E CRITÉRIOS DE ACEITE

**M0 — Fundação (A):** projeto Flutter, estrutura, CI local (`analyze`+`test`), arquivos de contrato, `Clock` injetável, fakes das interfaces.
*Aceite:* app abre numa tela vazia; testes rodam; contratos documentados.

**M1 — Motor + cuidados (A e B em paralelo):** necessidades, humor, `saudade`, catch-up, persistência SQLite, `timeScale` com modo teste; tela inicial com sprite *placeholder*, barras de necessidades e botões de cuidado.
*Aceite:* fechar o app, esperar (ou usar modo teste) e reabrir mostra o tempo decorrido corretamente; o bichinho nunca morre nem perde progresso; testes cobrem catch-up, piso de ausência e recuperação da saudade.

**M2 — Espécies em JSON (A):** schema + validador + **cão e gato** completos (fases, dieta, rotinas, sono).
*Aceite:* trocar o JSON muda o comportamento sem alterar código; fase muda no tempo certo; testes de validação falham em JSON inválido.

**M3 — Foto → desenho (B):** câmera/galeria, recorte (com fallback manual), estilização v1 com presets, prévia, salvar no app.
*Aceite:* fotografar um animal real e ver o bichinho desenhado na tela inicial, em menos de ~10 s num aparelho modesto, sem travar a interface; falha de segmentação não bloqueia o fluxo.

**M4 — Vida na tela (B):** animações (respirar, comer, brincar, dormir, pular), sobreposições de humor, cenário em camadas, ciclo dia/noite, interações por toque/arrastar.
*Aceite:* cada ação de cuidado tem feedback visual claro; fases mudam a aparência/proporção.

**M5 — Sons + notificações + rotinas (A e B):** sons por espécie/fase/situação, notificações gentis com limites e silêncio, rotinas diárias e recompensas.
*Aceite:* notificação chega no horário esperado e é cancelada quando a necessidade é atendida; `CREDITS.md` completo.

**M6 — Mais espécies e polimento (A e B):** coelho, pássaro, peixe, hamster, tartaruga; vários bichinhos; álbum de fotos por fase; backup/restauração em arquivo; acessibilidade (contraste, tamanhos de toque, leitor de tela); desempenho em aparelho modesto.
*Aceite:* cada espécie tem comportamento próprio verificável; APK dentro de um tamanho razoável (registre o tamanho); sem permissão `INTERNET` no release.

---

## 13. ESTA ETAPA (primeira execução)

Execute **apenas o M0**, e depois o M1 se o tempo permitir. Não implemente câmera nem estilização ainda. Ao final, entregue:

1. A árvore de pastas criada.
2. `AGENTS.md`, `TASKS.md`, `DECISIONS.md` e `docs/CONTRATOS.md` preenchidos.
3. O motor de necessidades/humor/catch-up com testes passando.
4. Instruções de 5 linhas para eu rodar o app no meu celular.
5. A lista do que decidiu sozinho e das dúvidas que realmente precisam de mim.
