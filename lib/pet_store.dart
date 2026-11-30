import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

enum Species { dog, cat }

class Pet {
  const Pet({
    required this.name,
    required this.species,
    required this.art,
    this.lastCare,
  });

  final String name;
  final Species species;
  final Uint8List art;
  final DateTime? lastCare;

  Pet caredAt(DateTime time) =>
      Pet(name: name, species: species, art: art, lastCare: time.toUtc());
}

class PetStore {
  PetStore(Directory directory) : _file = File('${directory.path}/pet.json');

  final File _file;
  File get _pending => File('${_file.path}.pending');

  Future<Pet?> load() async {
    if (await _pending.exists()) await _pending.delete();
    if (!await _file.exists()) return null;
    final json = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('Unknown save version');
    }
    final lastCare = json['lastCare'] as String?;
    return Pet(
      name: json['name'] as String,
      species: Species.values.byName(json['species'] as String),
      art: base64Decode(json['art'] as String),
      lastCare: lastCare == null ? null : DateTime.parse(lastCare),
    );
  }

  Future<void> save(Pet pet) async {
    try {
      await _pending.writeAsString(
        jsonEncode({
          'version': 1,
          'name': pet.name,
          'species': pet.species.name,
          'art': base64Encode(pet.art),
          'lastCare': pet.lastCare?.toIso8601String(),
        }),
        flush: true,
      );
      await _pending.rename(_file.path);
    } finally {
      if (await _pending.exists()) await _pending.delete();
    }
  }

  Future<void> remove() async {
    if (await _pending.exists()) await _pending.delete();
    if (await _file.exists()) await _file.delete();
  }
}
