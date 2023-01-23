# Em dia no Flutter

Com a [API em execução](../README.md), use `flutter pub get` e depois `flutter run -d chrome --web-port 8098`. Para Android, inicie o emulador, consulte `flutter devices` e use `flutter run -d ID_DO_EMULADOR`.

O [repositório](lib/todo_repository.dart) usa o endereço do host no emulador Android e a interface local no navegador. Para um aparelho Android conectado por USB, use `adb reverse tcp:5196 tcp:5196` e `flutter run --dart-define=API_URL=http://127.0.0.1:5196`.

Use `flutter analyze`, `flutter test` e `flutter build apk --debug` para validar a aplicação. O APK de depuração permite HTTP local.
