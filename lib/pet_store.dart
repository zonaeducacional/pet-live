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
    this.lastFed,
    this.adoptedAt,
    this.lastCompany,
    this.awakeSince,
    this.sleepSince,
    this.carePoints = 0,
    this.sleeping = false,
    this.lastAction,
  });

  final String name;
  final Species species;
  final Uint8List? art;
  final DateTime? lastCare;
  final DateTime? lastFed;
  final DateTime? adoptedAt, lastCompany, awakeSince, sleepSince;

  final int carePoints;
  final bool sleeping;
  final PetAction? lastAction;

  LifeStage get stage => LifeStage.fromCare(carePoints);

  DateTime? get nextMealAt => lastFed?.add(const Duration(hours: 6));

  bool needsFood(DateTime now) {
    final meal = nextMealAt;
    return meal == null || !now.isBefore(meal);
  }

  DateTime? get nextCompanyAt =>
      (lastCompany ?? adoptedAt)?.add(const Duration(hours: 24));

  DateTime? get wakeAt =>
      sleeping ? sleepSince?.add(const Duration(hours: 8)) : null;

  DateTime? get nextSleepAt =>
      (wakeAt ?? awakeSince ?? adoptedAt)?.add(const Duration(hours: 12));

  bool needsCompany(DateTime now) => _due(nextCompanyAt, now);
  bool needsSleep(DateTime now) => !sleeping && _due(nextSleepAt, now);

  bool _due(DateTime? time, DateTime now) =>
      time != null && !now.isBefore(time);

  Pet at(DateTime now) =>
      _due(wakeAt, now) ? _apply(PetAction.wake, wakeAt!) : this;

  Pet act(PetAction action, DateTime time) {
    final current = at(time);
    if (current.sleeping
        ? action != PetAction.wake
        : action == PetAction.wake) {
      return current;
    }
    return current._apply(action, time.toUtc());
  }

  Pet _apply(PetAction action, DateTime time) => Pet(
    name: name,
    species: species,
    art: art,
    adoptedAt: adoptedAt ?? time,
    lastCare: action == PetAction.care ? time : lastCare,
    lastFed: action == PetAction.feed ? time : lastFed,
    lastCompany: action == PetAction.care || action == PetAction.play
        ? time
        : lastCompany,
    awakeSince: action == PetAction.wake ? time : awakeSince,
    sleepSince: action == PetAction.sleep ? time : null,
    carePoints: action.earnsCare && stage != LifeStage.adult
        ? carePoints + 1
        : carePoints,
    sleeping: action == PetAction.sleep,
    lastAction: action,
  );
}

class PetStore {
  PetStore(Directory directory)
    : _file = File('${directory.path}/pet.json'),
      _caregiverFile = File('${directory.path}/caregiver.txt');

  final File _file;
  final File _caregiverFile;
  File get _pending => File('${_file.path}.pending');

  Future<bool> hasCaregiverChoice() => _caregiverFile.exists();

  Future<String> loadCaregiver() async => await _caregiverFile.exists()
      ? (await _caregiverFile.readAsString()).trim()
      : '';

  Future<void> saveCaregiver(String name) =>
      _write(_caregiverFile, name.trim());

  Future<List<Pet>> load() async {
    if (await _pending.exists()) await _pending.delete();
    if (!await _file.exists()) return [];
    final json = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
    final rows = switch (json['version']) {
      1 => [json],
      2 => (json['pets'] as List).cast<Map<String, dynamic>>(),
      _ => throw const FormatException('Unknown save version'),
    };
    final now = DateTime.now().toUtc();
    final pets = rows.map((row) => _decodePet(row, now)).toList();
    if (rows.any((row) => row['adoptedAt'] == null)) await save(pets);
    return pets;
  }

  Pet _decodePet(Map<String, dynamic> json, DateTime now) {
    DateTime? readDate(String field) => switch (json[field]) {
      final String value => DateTime.tryParse(value),
      _ => null,
    };
    final lastCare = readDate('lastCare');
    final sleeping = json['sleeping'] as bool? ?? false;
    final illustration = json['art'] as String?;
    return Pet(
      name: json['name'] as String,
      species: Species.values.byName(json['species'] as String),
      art: illustration == null ? null : base64Decode(illustration),
      lastCare: lastCare,
      lastFed: readDate('lastFed'),
      adoptedAt: readDate('adoptedAt') ?? now,
      lastCompany: readDate('lastCompany') ?? lastCare,
      awakeSince: readDate('awakeSince'),
      sleepSince: sleeping ? readDate('sleepSince') ?? now : null,
      carePoints: (json['carePoints'] as int? ?? 0).clamp(
        0,
        LifeStage.adult.minimum,
      ),
      sleeping: sleeping,
      lastAction: PetAction.values.asNameMap()[json['lastAction']],
    );
  }

  Future<void> save(List<Pet> pets) => _write(
    _file,
    jsonEncode({
      'version': 2,
      'pets': [
        for (final pet in pets)
          {
            'name': pet.name,
            'species': pet.species.name,
            'art': pet.art == null ? null : base64Encode(pet.art!),
            'lastCare': pet.lastCare?.toIso8601String(),
            'lastFed': pet.lastFed?.toIso8601String(),
            'adoptedAt': pet.adoptedAt?.toIso8601String(),
            'lastCompany': pet.lastCompany?.toIso8601String(),
            'awakeSince': pet.awakeSince?.toIso8601String(),
            'sleepSince': pet.sleepSince?.toIso8601String(),
            'mealDue': pet.nextMealAt?.millisecondsSinceEpoch ?? 0,
            'companyDue': pet.nextCompanyAt?.millisecondsSinceEpoch,
            'sleepDue': pet.nextSleepAt?.millisecondsSinceEpoch,
            'wakeDue': pet.wakeAt?.millisecondsSinceEpoch,
            'carePoints': pet.carePoints,
            'sleeping': pet.sleeping,
            'lastAction': pet.lastAction?.name,
          },
      ],
    }),
  );

  Future<void> _write(File destination, String contents) async {
    final pending = File('${destination.path}.pending');
    try {
      await pending.writeAsString(contents, flush: true);
      await pending.rename(destination.path);
    } finally {
      if (await pending.exists()) await pending.delete();
    }
  }
}
