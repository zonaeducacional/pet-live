import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'pet_portrait.dart';
import 'pet_store.dart';

class PetScene extends StatefulWidget {
  const PetScene({
    super.key,
    required this.pet,
    required this.reaction,
    required this.onTap,
  });

  final Pet pet;
  final (PetAction, int)? reaction;
  final VoidCallback? onTap;

  @override
  State<PetScene> createState() => _PetSceneState();
}

class _PetSceneState extends State<PetScene> with TickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final _reaction = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
    value: 1,
  );
  bool _reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _idle.stop();
      _reaction.value = 1;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PetScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reducedMotion && widget.reaction != oldWidget.reaction) {
      _reaction.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _reaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pet = widget.pet;
    return AspectRatio(
      aspectRatio: 1.18,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return AnimatedBuilder(
              animation: Listenable.merge([_idle, _reaction]),
              child: SpeciesHabitat(species: pet.species),
              builder: (context, habitat) {
                final progress = _reaction.value;
                final reaction = progress < 1 ? widget.reaction?.$1 : null;
                final wave = _reducedMotion
                    ? 0.0
                    : math.sin(_idle.value * math.pi * 2);
                final beat = math.sin(progress * math.pi);
                final jump = switch (reaction) {
                  PetAction.play =>
                    -width * .17 * (math.sin(progress * math.pi * 2).abs()),
                  PetAction.wake => -width * .06 * beat,
                  _ => 0.0,
                };
                final angle = switch (reaction) {
                  PetAction.feed =>
                    .14 * math.sin(progress * math.pi * 6).abs(),
                  PetAction.care => -.13 * beat,
                  PetAction.play => .16 * math.sin(progress * math.pi * 2),
                  _ => pet.sleeping ? -.11 : 0.0,
                };
                final icon = switch (reaction ?? pet.lastAction) {
                  PetAction.care => Icons.favorite_rounded,
                  PetAction.feed => Icons.restaurant_rounded,
                  PetAction.play => Icons.sports_baseball_rounded,
                  PetAction.sleep => Icons.bedtime_rounded,
                  PetAction.wake => Icons.wb_sunny_rounded,
                  null => null,
                };
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    habitat!,
                    if (pet.sleeping)
                      const ColoredBox(color: Color(0x33403261)),
                    Align(
                      alignment: const Alignment(0, .80),
                      child: Container(
                        width: width * .38,
                        height: width * .045,
                        decoration: BoxDecoration(
                          color: const Color(0x38332722),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, .82),
                      child: GestureDetector(
                        excludeFromSemantics: true,
                        onTap: widget.onTap,
                        child: Transform.translate(
                          offset: Offset(0, jump),
                          child: Transform.rotate(
                            angle: _reducedMotion
                                ? (pet.sleeping ? -.11 : 0)
                                : angle,
                            child: Transform.scale(
                              alignment: Alignment.bottomCenter,
                              scaleX:
                                  pet.stage.portraitScale * (1 - wave * .012),
                              scaleY:
                                  pet.stage.portraitScale * (1 + wave * .026),
                              child: SizedBox(
                                width: width * .66,
                                child: PetPortrait(
                                  species: pet.species,
                                  previousArt: pet.art,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (icon != null)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: ExcludeSemantics(
                          child: CircleAvatar(
                            backgroundColor: const Color(0xfffaf3e6),
                            foregroundColor: const Color(0xff944626),
                            child: Icon(icon),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
