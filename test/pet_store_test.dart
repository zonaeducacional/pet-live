import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pet_virtual/pet_store.dart';

void main() {
  late Directory directory;
  late PetStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('pet_store_test');
    store = PetStore(directory);
  });

  tearDown(() => directory.delete(recursive: true));

  test(
    'A photo save from version 0.1 retains artwork after an update',
    () async {
      final pet = Pet(
        name: 'Jujuba',
        species: Species.cat,
        art: Uint8List.fromList([3, 2, 1]),
      );
      final care = DateTime.utc(2026, 11, 30, 10);
      expect(await store.load(), isEmpty);
      await File('${directory.path}/pet.json').writeAsString(
        '{"version":1,"name":"Jujuba","species":"cat","art":"AwIB","lastCare":null}',
      );
      final original = (await store.load()).single;
      expect(original.art, pet.art);
      final newcomer = Pet(name: pet.name, species: pet.species);
      await store.save([original.act(PetAction.care, care), newcomer]);

      final pets = await PetStore(directory).load();
      expect(pets, hasLength(2));
      expect(pets.last.name, pet.name);
      expect(pets.last.species, pet.species);
      expect(pets.last.carePoints, 0);
      expect(pets.last.art, isNull);
      final restored = pets.first;
      expect(restored.name, pet.name);
      expect(restored.species, pet.species);
      expect(restored.art, pet.art);
      expect(restored.lastCare, care);
    },
  );

  test('Skipping the optional caregiver name is remembered', () async {
    expect(await store.hasCaregiverChoice(), isFalse);
    await store.saveCaregiver('');
    final reopened = PetStore(directory);
    expect(await reopened.hasCaregiverChoice(), isTrue);
    expect(await reopened.loadCaregiver(), isEmpty);
  });

  test('Hunger returns six hours after the saved meal', () async {
    const pet = Pet(name: 'Tico', species: Species.dog);
    final now = DateTime.utc(2026, 11, 30);
    expect(pet.needsFood(now), isTrue);
    final fed = pet.act(PetAction.feed, now);
    await store.save([fed.act(PetAction.care, now), pet]);
    final restored = await store.load();
    expect(restored.first.lastFed, now);
    expect(
      restored.first.needsFood(now.add(const Duration(minutes: 359))),
      isFalse,
    );
    expect(restored.first.needsFood(now.add(const Duration(hours: 6))), isTrue);
    expect(restored.last.needsFood(now), isTrue);
  });

  test(
    'Routine clocks are independent and sleep finishes automatically',
    () async {
      final start = DateTime.utc(2026, 11, 30, 9);
      final pet = Pet(name: 'Tico', species: Species.dog, adoptedAt: start);
      final bedtime = start.add(const Duration(hours: 12));
      expect(pet.needsSleep(bedtime), isTrue);
      expect(pet.needsCompany(bedtime), isFalse);
      final sleeping = pet.act(PetAction.sleep, bedtime);
      await store.save([sleeping, pet]);
      final restored = await store.load();
      final wake = bedtime.add(const Duration(hours: 8));
      expect(
        restored.first.at(wake.subtract(const Duration(seconds: 1))).sleeping,
        isTrue,
      );
      expect(restored.first.at(wake).sleeping, isFalse);
      expect(restored.first.at(wake).awakeSince, wake);
      expect(restored.first.at(wake).needsSleep(wake), isFalse);
      expect(restored.last.needsSleep(wake), isTrue);
      final tomorrow = start.add(const Duration(hours: 24));
      expect(pet.needsCompany(tomorrow), isTrue);
      expect(pet.act(PetAction.feed, tomorrow).needsCompany(tomorrow), isTrue);
      expect(pet.act(PetAction.play, tomorrow).needsCompany(tomorrow), isFalse);
      expect(pet.act(PetAction.care, tomorrow).needsCompany(tomorrow), isFalse);
    },
  );

  test('Care evolves the pet and rest cannot add points', () async {
    var pet = const Pet(name: 'Tico', species: Species.dog);
    final now = DateTime.utc(2026, 11, 30);
    for (var count = 0; count < 16; count++) {
      pet = pet.act(PetAction.play, now);
    }
    expect(pet.stage, LifeStage.adult);
    expect(pet.carePoints, 15);
    pet = pet.act(PetAction.sleep, now);
    expect(pet.act(PetAction.feed, now), same(pet));
    await store.save([pet]);
    final restored = (await store.load()).single;
    expect(restored.sleeping, isTrue);
    expect(restored.stage, LifeStage.adult);
  });

  test(
    'Abandoned writes are cleaned up and removal clears local data',
    () async {
      await store.save([
        Pet(name: 'Tico', species: Species.dog, art: Uint8List(1)),
      ]);
      final pending = File('${directory.path}/pet.json.pending');
      await pending.writeAsString('partial');
      expect((await store.load()).single.name, 'Tico');
      expect(await pending.exists(), isFalse);
      await store.save([]);
      expect(await store.load(), isEmpty);
      expect(await pending.exists(), isFalse);
    },
  );
}
