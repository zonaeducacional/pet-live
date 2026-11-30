import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pet_virtual/main.dart';
import 'package:pet_virtual/pet_store.dart';

void main() {
  testWidgets('Creates a pet from the gallery, restores care, and removes it', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('retrato_pet_widget');
    addTearDown(() => directory.deleteSync(recursive: true));
    final store = PetStore(directory);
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
    Future<void> scrollTo(Finder finder) async {
      for (var attempt = 0; attempt < 10; attempt++) {
        if (finder.hitTestable().evaluate().isNotEmpty) return;
        await tester.drag(find.byType(ListView), const Offset(0, -180));
        await tester.pumpAndSettle();
      }
      expect(finder.hitTestable(), findsOneWidget);
    }

    Future<void> tapVisible(Finder finder) async {
      await scrollTo(finder);
      await tester.tap(finder);
      await tester.pump();
    }

    expect(find.text('Escolha seu bichinho'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(11));
    await tapVisible(find.text('Caramelo brasileiro'));
    expect(find.byTooltip('Voltar à galeria'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Escolha seu bichinho'), findsOneWidget);
    await tapVisible(find.text('Panda'));
    final name = find.byType(TextFormField);
    await scrollTo(name);
    await tester.enterText(name, 'Jujuba');
    await tapVisible(find.text('Levar para o cantinho'));
    await finishIo();
    expect(find.text('Jujuba'), findsOneWidget);
    expect((await tester.runAsync(store.load))?.species, Species.panda);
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
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.load))?.name, 'Jujuba');
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remover bichinho'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await finishIo();
    expect(find.text('Escolha seu bichinho'), findsOneWidget);
    expect(await tester.runAsync(store.load), isNull);
  });
}
