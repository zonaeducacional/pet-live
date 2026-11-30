import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pet_virtual/main.dart';
import 'package:pet_virtual/pet_scene.dart';
import 'package:pet_virtual/pet_store.dart';

void main() {
  testWidgets('Creates a pet from the gallery, restores care, and removes it', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final directory = Directory.systemTemp.createTempSync('retrato_pet_widget');
    addTearDown(() => directory.deleteSync(recursive: true));
    final store = PetStore(directory);
    const channel = MethodChannel('pet_virtual/storage');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var muted = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'directory':
          return directory.path;
        case 'musicMuted':
          return muted;
        case 'setMusicMuted':
          muted = call.arguments as bool;
          return null;
        default:
          return null;
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> finishIo() async {
      for (var attempt = 0; attempt < 150; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        if (find
            .byWidgetPredicate(
              (widget) =>
                  widget is LinearProgressIndicator && widget.value == null,
            )
            .evaluate()
            .isEmpty) {
          return;
        }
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
    await tester.tap(find.byTooltip('Silenciar música'));
    await tester.pump();
    expect(muted, isTrue);
    expect(find.byTooltip('Ligar música'), findsOneWidget);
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
    await tapVisible(find.text('Fazer carinho'));
    await finishIo();
    expect((await tester.runAsync(store.load))!.lastCare, isNotNull);
    for (final action in ['Alimentar', 'Brincar', 'Alimentar', 'Brincar']) {
      await tapVisible(find.text(action));
      await finishIo();
    }
    expect((await tester.runAsync(store.load))!.stage, LifeStage.young);
    await tapVisible(find.text('Dormir'));
    await finishIo();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Alimentar'))
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const PetApp());
    await finishIo();
    expect(find.text('Jujuba'), findsOneWidget);
    expect(find.byTooltip('Ligar música'), findsOneWidget);
    await tapVisible(find.text('Acordar'));
    await finishIo();
    final awake = (await tester.runAsync(store.load))!;
    expect(awake.sleeping, isFalse);
    expect(awake.carePoints, 5);
    expect(awake.lastAction, PetAction.wake);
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
  testWidgets('The mascot breathes, jumps at play, and comes back down', (
    tester,
  ) async {
    const pet = Pet(name: 'Tico', species: Species.dog);

    Widget scene((PetAction, int)? reaction) => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 280,
          child: PetScene(pet: pet, reaction: reaction, onTap: null),
        ),
      ),
    );

    final transforms = find.descendant(
      of: find.byType(PetScene),
      matching: find.byType(Transform),
    );
    double vertOffset() =>
        tester.widget<Transform>(transforms.first).transform.entry(1, 3);
    double vertScale() =>
        tester.widget<Transform>(transforms.at(2)).transform.entry(1, 1);

    await tester.pumpWidget(scene(null));
    final atRest = vertScale();
    await tester.pump(const Duration(seconds: 1));
    expect(vertScale(), isNot(atRest));

    await tester.pumpWidget(scene((PetAction.play, 1)));
    await tester.pump(const Duration(milliseconds: 180));
    expect(vertOffset(), lessThan(0));
    await tester.pump(const Duration(seconds: 1));
    expect(vertOffset(), 0);
  });
}
