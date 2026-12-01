import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'pet_portrait.dart';
import 'pet_store.dart';

class PetClearing extends StatelessWidget {
  const PetClearing({super.key, required this.onSelect});

  final ValueChanged<Species>? onSelect;

  // Normalized centers, starting with the animals farthest from the viewer.
  static const _locations = {
    Species.bird: Offset(.27, .36),
    Species.panda: Offset(.50, .34),
    Species.monkey: Offset(.74, .37),
    Species.jaguar: Offset(.16, .55),
    Species.rabbit: Offset(.39, .53),
    Species.hen: Offset(.61, .55),
    Species.fox: Offset(.84, .56),
    Species.dog: Offset(.16, .77),
    Species.cat: Offset(.39, .79),
    Species.capybara: Offset(.62, .78),
    Species.meerkat: Offset(.85, .76),
  };

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: AspectRatio(
        aspectRatio: .82,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/habitats/clearing.webp',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Positioned(
                  top: height * .085,
                  left: width * .12,
                  right: width * .12,
                  child: Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        strings.title,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 54,
                          fontWeight: FontWeight.w900,
                          color: Color(0xff263a24),
                          shadows: [
                            Shadow(color: Color(0xffffeaaa), blurRadius: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                for (final entry in _locations.entries)
                  _animal(entry.key, entry.value, width, height, strings),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _animal(
    Species species,
    Offset center,
    double width,
    double height,
    AppLocalizations strings,
  ) {
    final size = width * (center.dy < .4 ? .205 : .225);
    final select = onSelect;
    final label = species.label(strings);
    return Positioned(
      left: center.dx * width - size / 2,
      top: center.dy * height - size / 2,
      width: size,
      height: size,
      child: Semantics(
        label: label,
        button: true,
        enabled: select != null,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey(species),
              onTap: select == null ? null : () => select(species),
              borderRadius: BorderRadius.circular(size / 2),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: const Alignment(0, .8),
                    child: Container(
                      width: size * .59,
                      height: size * .09,
                      decoration: BoxDecoration(
                        color: const Color(0x5942301d),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  PetPortrait(species: species),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
