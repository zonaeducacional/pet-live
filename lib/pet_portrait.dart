import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'pet_store.dart';

extension SpeciesLabel on Species {
  String label(AppLocalizations strings) => switch (this) {
    Species.dog => strings.dog,
    Species.cat => strings.cat,
    Species.bird => strings.bird,
    Species.hen => strings.hen,
    Species.jaguar => strings.jaguar,
    Species.meerkat => strings.meerkat,
    Species.panda => strings.panda,
    Species.monkey => strings.monkey,
    Species.rabbit => strings.rabbit,
    Species.capybara => strings.capybara,
    Species.fox => strings.fox,
  };

  String introduction(AppLocalizations strings) => switch (this) {
    Species.dog => strings.dogIntroduction,
    Species.cat => strings.catIntroduction,
    Species.bird => strings.birdIntroduction,
    Species.hen => strings.henIntroduction,
    Species.jaguar => strings.jaguarIntroduction,
    Species.meerkat => strings.meerkatIntroduction,
    Species.panda => strings.pandaIntroduction,
    Species.monkey => strings.monkeyIntroduction,
    Species.rabbit => strings.rabbitIntroduction,
    Species.capybara => strings.capybaraIntroduction,
    Species.fox => strings.foxIntroduction,
  };

  String habitatLabel(AppLocalizations strings) => switch (this) {
    Species.dog => strings.backyard,
    Species.cat => strings.habitat,
    Species.bird => strings.woodland,
    Species.hen => strings.coop,
    Species.jaguar => strings.rainforest,
    Species.meerkat => strings.kalahari,
    Species.panda => strings.bamboo,
    Species.monkey => strings.canopy,
    Species.rabbit => strings.meadow,
    Species.capybara => strings.wetland,
    Species.fox => strings.autumn,
  };
}

class SpeciesHabitat extends StatelessWidget {
  const SpeciesHabitat({super.key, required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/habitats/${species.name}.webp',
    fit: BoxFit.cover,
    excludeFromSemantics: true,
  );
}

class PetPortrait extends StatelessWidget {
  const PetPortrait({super.key, required this.species, this.previousArt});

  final Species species;
  final Uint8List? previousArt;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1,
        child: switch (previousArt) {
          final bytes? => Image.memory(bytes, fit: BoxFit.cover),
          null => Image.asset(
            'assets/pets/${species.name}.webp',
            fit: BoxFit.contain,
            gaplessPlayback: true,
          ),
        },
      ),
    ),
  );
}
