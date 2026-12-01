import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'pet_model_3d.dart';
import 'pet_portrait.dart';
import 'pet_store.dart';

class PetScene extends StatefulWidget {
  const PetScene({
    super.key,
    required this.pet,
    required this.reaction,
    required this.onTap,
    this.followX,
  });

  final Pet pet;
  final (PetAction, int)? reaction;
  final VoidCallback? onTap;
  final double? followX;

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
  double? _fingerX;
  double _modelYaw = -.38;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) _reaction.value = 1;
    _updateIdle();
  }

  void _updateIdle() {
    if (_reducedMotion || widget.pet.sleeping) {
      _idle.stop();
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PetScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateIdle();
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
    final use3D = pet.art == null;
    final now = DateTime.now();
    final hungry = !pet.sleeping && pet.needsFood(now);
    final tired = pet.needsSleep(now);
    final lonely = !pet.sleeping && pet.needsCompany(now);
    return AspectRatio(
      aspectRatio: 1.18,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: widget.onTap == null
                  ? null
                  : (event) => setState(() {
                      _fingerX = (event.localPosition.dx / width * 2 - 1).clamp(
                        -1.0,
                        1.0,
                      );
                      if (use3D && width > 0) {
                        _modelYaw =
                            (_modelYaw + event.delta.dx / width * 4.2) %
                            (math.pi * 2);
                      }
                    }),
              onHorizontalDragEnd: widget.onTap == null
                  ? null
                  : (_) => setState(() => _fingerX = null),
              onHorizontalDragCancel: widget.onTap == null
                  ? null
                  : () => setState(() => _fingerX = null),
              child: AnimatedBuilder(
                animation: Listenable.merge([_idle, _reaction]),
                child: SpeciesHabitat(species: pet.species),
                builder: (context, habitat) {
                  final progress = _reaction.value;
                  final reaction = progress < 1 ? widget.reaction?.$1 : null;
                  final wave = _reducedMotion || pet.sleeping
                      ? 0.0
                      : math.sin(_idle.value * math.pi * 2) *
                            (lonely ? .35 : 1);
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
                    _ =>
                      pet.sleeping
                          ? -.11
                          : tired
                          ? .08 * wave.abs()
                          : 0.0,
                  };
                  final emotion = switch (reaction ??
                      ((tired || hungry || lonely) ? null : pet.lastAction)) {
                    PetAction.care => '🥰',
                    PetAction.feed => '😋',
                    PetAction.play => '😄',
                    PetAction.sleep => '💤',
                    PetAction.wake => '😊',
                    null =>
                      tired
                          ? '😴'
                          : hungry
                          ? '🥣'
                          : lonely
                          ? '🥺'
                          : null,
                  };
                  final petX =
                      widget.followX ??
                      (pet.sleeping ? 0 : _fingerX ?? wave * .24);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      habitat!,
                      if (!pet.sleeping)
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _PaperMotes(
                              _reducedMotion ? 0 : _idle.value,
                            ),
                          ),
                        ),
                      if (pet.sleeping)
                        const ColoredBox(color: Color(0x33403261)),
                      Align(
                        alignment: Alignment(petX, .80),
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
                        alignment: Alignment(petX, .82),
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
                                  child: use3D
                                      ? PetModel3D(
                                          species: pet.species,
                                          yaw:
                                              _modelYaw +
                                              (widget.followX ?? wave * .22) *
                                                  1.15,
                                          phase: _reducedMotion || pet.sleeping
                                              ? 0
                                              : _idle.value,
                                          progress: progress,
                                          action: reaction,
                                          sleeping: pet.sleeping,
                                        )
                                      : PetPortrait(
                                          species: pet.species,
                                          previousArt: pet.art,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (emotion != null)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: ExcludeSemantics(
                            child: CircleAvatar(
                              backgroundColor: const Color(0xfffaf3e6),
                              foregroundColor: const Color(0xff944626),
                              child: Text(
                                emotion,
                                style: const TextStyle(fontSize: 22),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PaperMotes extends CustomPainter {
  const _PaperMotes(this.phase);

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    for (var index = 0; index < 7; index++) {
      final angle = (phase + index * .17) * math.pi * 2;
      final x = size.width * (.10 + index * .13 + .031 * math.sin(angle));
      final y = size.height * (.18 + (index % 3) * .16 + .05 * math.cos(angle));
      final center = Offset(x, y);
      final radius = index.isEven ? 3.0 : 2.0;
      canvas.drawCircle(
        center,
        radius * 2.3,
        Paint()..color = const Color(0x32ffd484),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = const Color(0xffffe7a6),
      );
    }
  }

  @override
  bool shouldRepaint(_PaperMotes oldDelegate) => oldDelegate.phase != phase;
}
