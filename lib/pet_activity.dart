import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'pet_footer.dart';
import 'pet_scene.dart';
import 'pet_store.dart';

enum PetActivity { fireflies, toy }

class PetActivityScreen extends StatefulWidget {
  const PetActivityScreen({
    super.key,
    required this.pet,
    required this.activity,
  });

  final Pet pet;
  final PetActivity activity;

  @override
  State<PetActivityScreen> createState() => _PetActivityScreenState();
}

class _PetActivityScreenState extends State<PetActivityScreen> {
  static const _lights = [
    Alignment(-.72, -.26),
    Alignment(.58, -.58),
    Alignment(-.19, -.76),
    Alignment(.75, .10),
    Alignment(-.48, -.52),
  ];
  static const _marks = [
    Alignment(-.68, .06),
    Alignment(.67, -.15),
    Alignment(.18, -.65),
  ];

  int _steps = 0;
  int? _toyPointer;
  Alignment _toy = const Alignment(0, -.22);

  bool get _isToy => widget.activity == PetActivity.toy;
  int get _goal => _isToy ? _marks.length : _lights.length;
  bool get _done => _steps == _goal;

  void _advance() {
    if (!_done) setState(() => _steps++);
  }

  void _drag(Offset delta, Size board) {
    if (_done || board.isEmpty) return;
    setState(() {
      final x = (_toy.x + 2 * delta.dx / board.width).clamp(-.85, .85);
      final y = (_toy.y + 2 * delta.dy / board.height).clamp(-.80, .30);
      _toy = Alignment(x, y);
      final mark = _marks[_steps];
      final distance = Offset(
        (mark.x - x) * board.width / 2,
        (mark.y - y) * board.height / 2,
      ).distance;
      if (distance <= 28) {
        _steps++;
        if (_done) _toyPointer = null;
      }
    });
  }

  void _releaseToy(PointerEvent event) {
    if (_toyPointer == event.pointer) setState(() => _toyPointer = null);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final title = _isToy ? strings.toyGame : strings.fireflyGame;
    return Scaffold(
      bottomNavigationBar: const PetFooter(),
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              physics: _toyPointer == null
                  ? null
                  : const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                Text(_isToy ? strings.toyHelp : strings.fireflyHelp),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _done
                        ? strings.activityDone
                        : strings.activityProgress(_steps, _goal),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 12),
                AspectRatio(
                  aspectRatio: 1.18,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Align positions a 48 px control within the available travel.
                      final board = Size(
                        constraints.maxWidth - 48,
                        constraints.maxHeight - 48,
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          PetScene(
                            pet: widget.pet,
                            reaction: _steps == 0
                                ? null
                                : (PetAction.play, _steps),
                            onTap: null,
                            followX: _isToy
                                ? _toy.x
                                : _steps == 0
                                ? null
                                : _lights[_steps - 1].x,
                          ),
                          if (!_done && !_isToy)
                            Align(
                              alignment: _lights[_steps],
                              child: IconButton.filledTonal(
                                key: ValueKey(_steps),
                                tooltip: strings.catchFirefly,
                                onPressed: _advance,
                                icon: const Icon(Icons.auto_awesome_rounded),
                              ),
                            ),
                          if (!_done && _isToy) ...[
                            Align(
                              alignment: _marks[_steps],
                              child: IconButton.filledTonal(
                                tooltip: strings.leadToy,
                                onPressed: () {
                                  if (_done) return;
                                  setState(() {
                                    _toy = _marks[_steps];
                                    _steps++;
                                    if (_done) _toyPointer = null;
                                  });
                                },
                                icon: const Icon(Icons.adjust_rounded),
                              ),
                            ),
                            Align(
                              alignment: _toy,
                              child: Semantics(
                                label: strings.paperToy,
                                child: Listener(
                                  onPointerDown: (event) {
                                    if (_toyPointer == null) {
                                      setState(
                                        () => _toyPointer = event.pointer,
                                      );
                                    }
                                  },
                                  onPointerMove: (event) {
                                    if (_toyPointer == event.pointer) {
                                      _drag(event.delta, board);
                                    }
                                  },
                                  onPointerUp: _releaseToy,
                                  onPointerCancel: _releaseToy,
                                  child: const CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Color(0xffa04628),
                                    foregroundColor: Color(0xfffff2db),
                                    child: Icon(Icons.toys_rounded),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                if (_done) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(strings.activityFinish),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
