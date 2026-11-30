# Retrato Pet

Jogo Android offline para adotar um bichinho ilustrado, escolher o nome e
cuidar dele em seu habitat de colagem. Carinho, alimentação e brincadeira
contam para a evolução de filhote até adulto.
[Spec Kit](specs/003-cantinho-vivo/spec.md).

## Rodar

1. Configure Flutter estável e o Android SDK.
2. Execute `flutter pub get`.
3. Conecte um Android com depuração USB e execute `flutter run`.
4. Para gerar um APK, execute `flutter build apk --release`.
5. Rode `scripts/check-release.sh` para conferir o manifesto do APK.

O APK gerado usa a chave local de depuração para instalações de teste.

Para verificar o código, rode `flutter analyze` e `flutter test`.
O roteiro de adoção em modo avião está em
[TESTES_MANUAIS.md](docs/TESTES_MANUAIS.md).
