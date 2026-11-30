import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pet_virtual/main.dart';
import 'package:pet_virtual/pet_store.dart';

class _Gallery extends ImagePickerPlatform {
  _Gallery(this.photo);

  final XFile photo;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    expect(source, ImageSource.gallery);
    return photo;
  }
}

void main() {
  testWidgets('Creates a pet from the gallery, restores care, and removes it', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('retrato_pet_widget');
    addTearDown(() => directory.deleteSync(recursive: true));
    final store = PetStore(directory);
    final initialPicker = ImagePickerPlatform.instance;
    addTearDown(() => ImagePickerPlatform.instance = initialPicker);
    ImagePickerPlatform.instance = _Gallery(
      XFile.fromData(
        img.encodePng(img.Image(width: 80, height: 60)),
        name: 'foto.png',
      ),
    );

    const channel = MethodChannel('pet_virtual/storage');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'directory' ? directory.path : null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> finishIo() async {
      for (var attempt = 0; attempt < 150; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        if (find.byType(LinearProgressIndicator).evaluate().isEmpty) return;
      }
      fail('Timed out waiting for local storage');
    }

    await tester.pumpWidget(const PetApp());
    await finishIo();
    Future<void> scrollTo(Finder finder) => tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    Future<void> tapVisible(Finder finder) async {
      await scrollTo(finder);
      await tester.tap(finder);
      await tester.pump();
    }

    await tapVisible(find.text('Escolher da galeria'));
    await finishIo();
    expect(find.text('Enquadre seu bichinho'), findsOneWidget);
    await tapVisible(find.text('Gerar desenho'));
    await finishIo();
    expect(find.text('Conheça seu bichinho'), findsOneWidget);
    final name = find.byType(TextFormField);
    await scrollTo(name);
    await tester.enterText(name, 'Jujuba');
    await tapVisible(find.text('Gato'));
    await tapVisible(find.text('Levar para o cantinho'));
    await finishIo();
    expect(find.text('Jujuba'), findsOneWidget);
    expect((await tester.runAsync(store.load))?.species, Species.cat);
    final careButton = find.widgetWithText(FilledButton, 'Fazer carinho');
    await tester.scrollUntilVisible(careButton, 200);
    await tester.tap(careButton);
    await tester.pump();
    await finishIo();
    final cared = await tester.runAsync(store.load);
    expect(cared!.lastCare, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const PetApp());
    await finishIo();
    expect(find.text('Jujuba'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Último carinho em'),
      180,
    );

    final remove = find.widgetWithText(TextButton, 'Remover bichinho');
    await tester.scrollUntilVisible(remove, 200);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remover bichinho'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await finishIo();
    expect(find.text('Seu bichinho, em desenho'), findsOneWidget);
    expect(await tester.runAsync(store.load), isNull);
  });
}
