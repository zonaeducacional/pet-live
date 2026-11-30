# Plano de implementação

- Plataforma: Android API 24+, Flutter estável e Dart, interface em português.
- Importação: seletor de fotos do Android com recuperação após perda da
  atividade. Normalizar a orientação e descartar a cópia de trabalho do seletor.
- Imagem: calcular o recorte no espaço da foto e exibi-lo em escala na tela.
  A ilustração é feita em isolate. O formato do resultado é PNG.
- Estado: um arquivo versionado no diretório sem backup com nome, espécie,
  data do último carinho e ilustração. Substituir o arquivo ao terminar de gravar.
- Entrega: analisar, testar, compilar APK e inspecionar o manifesto.
  Executar o roteiro em aparelho para confirmar galeria, reinício em modo avião,
  desempenho e reconhecimento pelo dono.
