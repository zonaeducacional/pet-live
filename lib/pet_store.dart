import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

enum Species {
  dog,
  cat,
  bird,
  hen,
  jaguar,
  meerkat,
  panda,
  monkey,
  rabbit,
  capybara,
  fox,
}

enum PetAction {
  care,
  feed,
  play,
  sleep,
  wake;

  bool get earnsCare => this == care || this == feed || this == play;
}

enum LifeStage {
  baby(0, 5, .83),
  young(5, 15, .92),
  adult(15, null, 1);

  const LifeStage(this.minimum, this.nextGoal, this.portraitScale);
  final int minimum;
  final int? nextGoal;
  final double portraitScale;

  static LifeStage fromCare(int points) =>
      values.lastWhere((stage) => points >= stage.minimum, orElse: () => baby);
}

class Pet {
  const Pet({
    required this.name,
    required this.species,
    this.art,
    this.lastCare,
    this.carePoints = 0,
    this.sleeping = false,
    this.lastAction,
  });

  final String name;
  final Species species;
  final Uint8List? art;
  final DateTime? lastCare;

  final int carePoints;
  final bool sleeping;
  final PetAction? lastAction;

  LifeStage get stage => LifeStage.fromCare(carePoints);

  Pet act(PetAction action, DateTime time) {
    if (sleeping ? action != PetAction.wake : action == PetAction.wake) {
      return this;
    }
    return Pet(
      name: name,
      species: species,
      art: art,
      lastCare: action == PetAction.care ? time.toUtc() : lastCare,
      carePoints: action.earnsCare && stage != LifeStage.adult
          ? carePoints + 1
          : carePoints,
      sleeping: action == PetAction.sleep,
      lastAction: action,
    );
  }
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
    final illustration = json['art'] as String?;
    return Pet(
      name: json['name'] as String,
      species: Species.values.byName(json['species'] as String),
      art: illustration == null ? null : base64Decode(illustration),
      lastCare: lastCare == null ? null : DateTime.parse(lastCare),
      carePoints: (json['carePoints'] as int? ?? 0).clamp(
        0,
        LifeStage.adult.minimum,
      ),
      sleeping: json['sleeping'] as bool? ?? false,
      lastAction: PetAction.values.asNameMap()[json['lastAction']],
    );
  }

  Future<void> save(Pet pet) async {
    try {
      await _pending.writeAsString(
        jsonEncode({
          'version': 1,
          'name': pet.name,
          'species': pet.species.name,
          'art': switch (pet.art) {
            final bytes? => base64Encode(bytes),
            null => null,
          },
          'lastCare': pet.lastCare?.toIso8601String(),
          'carePoints': pet.carePoints,
          'sleeping': pet.sleeping,
          'lastAction': pet.lastAction?.name,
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
