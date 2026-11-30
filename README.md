# Retrato Pet

MVP Android de um bichinho criado a partir de uma foto, com ilustração
gerada no aparelho e carinho salvo localmente. A especificação está em
[Primeiro bichinho](specs/001-primeiro-pet/spec.md).

## Rodar

1. Configure Flutter estável e o Android SDK.
2. Execute `flutter pub get`.
3. Conecte um Android com depuração USB e execute `flutter run`.
4. Para gerar um APK, execute `flutter build apk --release`.
5. Rode `scripts/check-release.sh` para conferir o manifesto do APK.

O APK gerado usa a chave local de depuração para instalações de teste.

Para verificar o código, rode `flutter analyze` e `flutter test`.
O roteiro de galeria, modo avião e reconhecimento está em
[TESTES_MANUAIS.md](docs/TESTES_MANUAIS.md).
