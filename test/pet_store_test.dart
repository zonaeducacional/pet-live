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
      expect(await store.load(), isNull);
      await File('${directory.path}/pet.json').writeAsString(
        '{"version":1,"name":"Jujuba","species":"cat","art":"AwIB","lastCare":null}',
      );
      final original = (await store.load())!;
      expect(original.art, pet.art);
      await store.save(original.caredAt(care));

      final restored = (await PetStore(directory).load())!;
      expect(restored.name, pet.name);
      expect(restored.species, pet.species);
      expect(restored.art, pet.art);
      expect(restored.lastCare, care);
    },
  );

  test(
    'Abandoned writes are cleaned up and removal clears local data',
    () async {
      await store.save(
        Pet(name: 'Tico', species: Species.dog, art: Uint8List(1)),
      );
      final pending = File('${directory.path}/pet.json.pending');
      await pending.writeAsString('partial');
      expect((await store.load())?.name, 'Tico');
      expect(await pending.exists(), isFalse);
      await store.remove();
      expect(await store.load(), isNull);
      expect(await directory.list().isEmpty, isTrue);
    },
  );
}
