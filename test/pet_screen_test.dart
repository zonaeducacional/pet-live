import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pet_virtual/l10n/app_localizations.dart';
import 'package:pet_virtual/pet_footer.dart';
import 'package:pet_virtual/pet_model_3d.dart';
import 'package:pet_virtual/main.dart';
import 'package:pet_virtual/pet_clearing.dart';
import 'package:pet_virtual/pet_portrait.dart';
import 'package:pet_virtual/pet_scene.dart';
import 'package:pet_virtual/pet_store.dart';

void main() {
  testWidgets('Dedication wraps above the system inset on a narrow screen', (
    tester,
  ) async {
    const footer = PetFooter();
    const safeBottom = 24.0;
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.padding = const FakeViewPadding(bottom: safeBottom);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(bottomNavigationBar: footer),
      ),
    );
    await tester.pumpAndSettle();

    final text = find.descendant(
      of: find.byWidget(footer),
      matching: find.byType(Text),
    );
    final bounds = tester.getRect(text);
    expect(text.hitTestable(), findsOneWidget);
    expect(bounds.height, greaterThan(48));
    expect(bounds.left, greaterThanOrEqualTo(0));
    expect(bounds.right, lessThanOrEqualTo(320));
    expect(bounds.bottom, lessThanOrEqualTo(640 - safeBottom));
    expect(tester.takeException(), isNull);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pump();
    expect(text, findsNothing);

    tester.view.resetViewInsets();
    await tester.pump();
    expect(text.hitTestable(), findsOneWidget);
  });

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
    int? reminderMinutes;
    var exactAlarmRequests = 0;
    var soundTests = 0;
    final petSounds = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'directory':
          return directory.path;
        case 'playPetSound':
          petSounds.add(call.arguments as String);
          return null;
        case 'reminderExactAccess':
          return false;
        case 'requestExactReminder':
          exactAlarmRequests++;
          return null;
        case 'testReminderSound':
          soundTests++;
          return 'silent';
        case 'reminderTime':
          return reminderMinutes;
        case 'setReminderTime':
          final minutes = call.arguments as int;
          reminderMinutes = minutes < 0 ? null : minutes;
          return true;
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

    void expectDedication() {
      expect(
        find
            .text(
              'Pet Live é um presente de fim de ano para os meus alunos do 6º ano. '
              '2026. Professor Sérgio Araújo.',
            )
            .hitTestable(),
        findsOneWidget,
      );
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

    await tester.pumpAndSettle();
    expect(find.text('Como posso chamar você?'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '  Marina  ');
    await tester.tap(find.text('Salvar nome'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await finishIo();
    expect(find.text('Olá, Marina!'), findsOneWidget);
    expectDedication();
    expect(await tester.runAsync(store.loadCaregiver), 'Marina');

    await tester.tap(find.byTooltip('Lembrete diário'));
    await tester.pumpAndSettle();
    expect(find.text('O lembrete diário está desligado.'), findsOneWidget);
    await tester.tap(find.text('Testar som'));
    await tester.pumpAndSettle();
    expect(soundTests, 1);
    expect(reminderMinutes, isNull);
    expect(
      find.text('O Android está configurado para mostrar este aviso sem som.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Lembrete diário'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escolher horário'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(reminderMinutes, 18 * 60);
    await tester.tap(find.byTooltip('Lembrete diário'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Permitir horário exato'),
      ),
    );
    await tester.pumpAndSettle();
    expect(exactAlarmRequests, 1);
    expect(reminderMinutes, 18 * 60);
    await tester.tap(find.byTooltip('Lembrete diário'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desligar'));
    await tester.pumpAndSettle();
    expect(reminderMinutes, isNull);

    final opening = tester.widget<Scaffold>(find.byType(Scaffold));
    final openingBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(opening.backgroundColor, const Color(0xffedf3e8));
    expect(openingBar.backgroundColor, opening.backgroundColor);
    expect(openingBar.scrolledUnderElevation, 0);
    expect(find.text('Pet Live'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PetClearing),
        matching: find.byType(PetPortrait),
      ),
      findsNWidgets(11),
    );
    await tapVisible(find.byKey(const ValueKey(Species.fox)));
    expect(find.text('Raposa'), findsOneWidget);
    expect(find.byTooltip('Voltar à clareira'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PetClearing), findsOneWidget);
    await tapVisible(find.text('Adotar um bichinho'));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xfffaf3e6),
    );
    expect(find.text('Escolha seu bichinho'), findsOneWidget);
    expectDedication();
    expect(find.byType(Card), findsNWidgets(11));
    await tester.tap(find.byTooltip('Silenciar som'));
    await tester.pump();
    expect(muted, isTrue);
    expect(find.byTooltip('Ligar som'), findsOneWidget);
    await tapVisible(find.text('Caramelo brasileiro'));
    expect(find.byTooltip('Voltar à galeria'), findsOneWidget);
    expectDedication();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Escolha seu bichinho'), findsOneWidget);
    await tapVisible(find.text('Panda'));
    final name = find.byType(TextFormField);
    await scrollTo(name);
    await tester.enterText(name, 'Jujuba');
    await tapVisible(find.text('Levar para o cantinho'));
    await finishIo();
    await tester.pumpAndSettle();
    expect(find.text('Olá, Marina! Eu sou Jujuba!'), findsOneWidget);
    expect(find.textContaining('bosque de bambu'), findsOneWidget);
    expect(find.text('Como cuidar de mim'), findsOneWidget);
    await tester.tap(find.text('Vamos lá'));
    await tester.pumpAndSettle();
    expect(find.text('Jujuba'), findsOneWidget);
    expectDedication();
    expect(find.text('Está com fome.'), findsOneWidget);
    expect((await tester.runAsync(store.load))!.first.species, Species.panda);
    final scene = find.byType(PetScene);
    final alignments = find.descendant(of: scene, matching: find.byType(Align));
    final portrait = alignments.at(1);
    double portraitX() =>
        (tester.widget<Align>(portrait).alignment as Alignment).x;
    final initialX = portraitX();
    final swipe = await tester.startGesture(tester.getCenter(scene));
    await swipe.moveBy(const Offset(32, 0));
    await swipe.moveBy(const Offset(90, 0));
    await tester.pump();
    expect(portraitX(), greaterThan(initialX));
    await swipe.up();
    await tester.pump();
    expect(portraitX(), initialX);
    expect((await tester.runAsync(store.load))!.first.carePoints, 0);
    await tapVisible(find.text('Fazer carinho'));
    await finishIo();
    expect((await tester.runAsync(store.load))!.first.lastCare, isNotNull);
    expect(petSounds, ['panda']);
    expect(find.text('Ficou feliz com o carinho!'), findsOneWidget);
    await tapVisible(find.text('Alimentar'));
    await finishIo();
    expect(find.text('Comeu e ficou satisfeito!'), findsOneWidget);
    expect(find.text('Está com fome.'), findsNothing);
    for (final action in ['Brincar', 'Alimentar', 'Brincar']) {
      await tapVisible(find.text(action));
      await finishIo();
    }
    expect((await tester.runAsync(store.load))!.first.stage, LifeStage.young);
    await tapVisible(find.text('Vaga-lumes'));
    await tester.pumpAndSettle();
    final light = find.byTooltip('Pegar vaga-lume');
    expectDedication();
    await tester.tap(light);
    await tester.pump();
    expect(find.text('1 de 5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.load))!.first.carePoints, 5);

    await tapVisible(find.text('Vaga-lumes'));
    await tester.pumpAndSettle();
    final lightPositions = <Offset>{};
    for (var index = 0; index < 5; index++) {
      lightPositions.add(tester.getCenter(light));
      await tester.tap(light);
      await tester.pump();
    }
    expect(lightPositions, hasLength(5));
    expect(find.text('Brincadeira concluída!'), findsOneWidget);
    await tapVisible(find.text('Voltar ao cantinho'));
    await tester.pump(const Duration(milliseconds: 350));
    await finishIo();
    expect((await tester.runAsync(store.load))!.first.carePoints, 6);

    await tapVisible(find.text('Brinquedo de papel'));
    await tester.pumpAndSettle();
    final mark = find.byTooltip('Levar o brinquedo até a marca');
    expectDedication();
    final toy = find.byIcon(Icons.toys_rounded);
    await tester.drag(toy, const Offset(36, 0));
    await tester.pump();
    expect(find.text('0 de 3'), findsOneWidget);
    await tester.drag(toy, tester.getCenter(mark) - tester.getCenter(toy));
    await tester.pump();
    expect(find.text('1 de 3'), findsOneWidget);
    for (var index = 0; index < 2; index++) {
      await tester.tap(mark);
      await tester.pump();
    }
    expect(find.text('Brincadeira concluída!'), findsOneWidget);
    await tapVisible(find.text('Voltar ao cantinho'));
    await tester.pump(const Duration(milliseconds: 350));
    await finishIo();
    expect((await tester.runAsync(store.load))!.first.carePoints, 7);

    await tapVisible(find.text('Dormir'));
    await finishIo();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Alimentar'))
          .onPressed,
      isNull,
    );
    expect(find.text('Vaga-lumes'), findsNothing);
    expect(find.text('Brinquedo de papel'), findsNothing);
    await tapVisible(find.byTooltip('Voltar aos meus bichinhos'));
    expect(find.text('Meus bichinhos'), findsOneWidget);
    expectDedication();
    await tapVisible(find.text('Adotar outro bichinho'));
    await tapVisible(find.text('Caramelo brasileiro'));
    await scrollTo(name);
    await tester.enterText(name, 'Tico');
    await tapVisible(find.text('Levar para o cantinho'));
    await finishIo();
    await tester.pumpAndSettle();
    expect(find.text('Olá, Marina! Eu sou Tico!'), findsOneWidget);
    expect(find.textContaining('quintal'), findsOneWidget);
    expect(find.text('Como cuidar de mim'), findsOneWidget);
    await tester.tap(find.text('Vamos lá'));
    await tester.pumpAndSettle();
    expect(find.text('Tico'), findsOneWidget);
    await tapVisible(find.text('Fazer carinho'));
    await finishIo();
    expect(petSounds, ['panda', 'dog']);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Meus bichinhos'), findsOneWidget);
    final both = (await tester.runAsync(store.load))!;
    expect(both.map((pet) => pet.name), ['Jujuba', 'Tico']);
    expect(both.map((pet) => pet.carePoints), [7, 1]);
    expect(both.map((pet) => pet.sleeping), [true, false]);
    expect(both.first.lastFed, isNotNull);
    expect(both.last.lastFed, isNull);
    final awakeCard = find.ancestor(
      of: find.text('Tico'),
      matching: find.byType(Card),
    );
    final quickFeed = find.descendant(
      of: awakeCard,
      matching: find.text('Alimentar'),
    );
    await tapVisible(quickFeed);
    await finishIo();
    final quicklyFed = (await tester.runAsync(store.load))!;
    expect(quicklyFed.last.lastFed, isNotNull);
    expect(quicklyFed.first.lastFed, both.first.lastFed);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const PetApp());
    await finishIo();
    expect(find.byType(PetClearing), findsOneWidget);
    expect(find.text('Olá, Marina!'), findsOneWidget);
    await tester.tap(find.byTooltip('Nome do cuidador'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Lia');
    await tester.tap(find.text('Salvar nome'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await finishIo();
    expect(find.text('Olá, Lia!'), findsOneWidget);
    await tapVisible(find.text('Meus bichinhos'));
    expect(find.text('Jujuba'), findsOneWidget);
    expect(find.byTooltip('Ligar som'), findsOneWidget);
    expect(find.text('Tico'), findsOneWidget);
    await tapVisible(find.text('Jujuba'));
    expect(find.byType(AlertDialog), findsNothing);
    await tapVisible(find.byTooltip('Sobre meu bichinho'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Lia! Eu sou Jujuba!'), findsOneWidget);
    await tester.tap(find.text('Vamos lá'));
    await tester.pumpAndSettle();
    await tapVisible(find.text('Acordar'));
    await finishIo();
    final awake = (await tester.runAsync(store.load))!.first;
    expect(awake.sleeping, isFalse);
    expect(find.text('Está com fome.'), findsNothing);
    expect(awake.carePoints, 7);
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
    expect((await tester.runAsync(store.load))!.first.name, 'Jujuba');
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remover bichinho'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await finishIo();
    expect(find.text('Meus bichinhos'), findsOneWidget);
    expect(find.text('Tico'), findsOneWidget);
    expect(find.text('Jujuba'), findsNothing);
    expect((await tester.runAsync(store.load))!.single.name, 'Tico');
  });
  testWidgets('All species use rotatable 3D models in their own scene', (
    tester,
  ) async {
    for (final species in Species.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 220,
              child: PetScene(
                key: ValueKey(species),
                pet: Pet(name: species.name, species: species),
                reaction: null,
                onTap: null,
              ),
            ),
          ),
        ),
      );
      final model = tester.widget<PetModel3D>(find.byType(PetModel3D));
      expect(model.species, species);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('The mascot breathes, jumps at play, and comes back down', (
    tester,
  ) async {
    const pet = Pet(name: 'Tico', species: Species.dog);

    Widget scene((PetAction, int)? reaction) => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 280,
          child: PetScene(pet: pet, reaction: reaction, onTap: () {}),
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
    final caramelo = find.byType(PetModel3D);
    expect(caramelo, findsOneWidget);
    double yaw() => tester.widget<PetModel3D>(caramelo).yaw;
    final startingYaw = yaw();
    final swipe = await tester.startGesture(tester.getCenter(caramelo));
    await swipe.moveBy(const Offset(35, 0));
    await swipe.moveBy(const Offset(55, 0));
    await tester.pump();
    expect(yaw(), isNot(closeTo(startingYaw, .2)));
    final turnedYaw = yaw();
    await swipe.up();
    await tester.pump();
    expect(yaw(), closeTo(turnedYaw, .01));

    final atRest = vertScale();
    await tester.pump(const Duration(seconds: 1));
    expect(vertScale(), isNot(atRest));

    await tester.pumpWidget(scene((PetAction.play, 1)));
    await tester.pump(const Duration(milliseconds: 180));
    expect(vertOffset(), lessThan(0));
    expect(tester.widget<PetModel3D>(caramelo).action, PetAction.play);
    await tester.pump(const Duration(seconds: 1));
    expect(vertOffset(), 0);

    final artwork = await tester.runAsync(
      () => rootBundle.load('assets/pets/dog.webp'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 280,
            child: PetScene(
              pet: Pet(
                name: 'Tico',
                species: Species.dog,
                art: artwork!.buffer.asUint8List(),
              ),
              reaction: null,
              onTap: null,
            ),
          ),
        ),
      ),
    );
    expect(caramelo, findsNothing);
    expect(find.byType(PetPortrait), findsOneWidget);
  });
}
