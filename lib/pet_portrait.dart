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
}

class PetPortrait extends StatelessWidget {
  const PetPortrait({super.key, required this.species, this.previousArt});

  final Species species;
  final Uint8List? previousArt;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 1,
        child: switch (previousArt) {
          final bytes? => Image.memory(bytes, fit: BoxFit.cover),
          null => CustomPaint(painter: _PetPainter(species)),
        },
      ),
    ),
  );
}

class _PetPainter extends CustomPainter {
  const _PetPainter(this.species);

  final Species species;
  static const _ink = Color(0xff3e3030);
  static const _cream = Color(0xffffedd2);
  static const _pink = Color(0xffe99591);

  @override
  void paint(Canvas canvas, Size size) {
    final (coat, accent, background) = switch (species) {
      Species.dog => (0xffd58a43, 0xff9c542c, 0xfff5deb2),
      Species.cat => (0xff8893a8, 0xff535e78, 0xffdeddee),
      Species.bird => (0xff68a896, 0xff327269, 0xffdbe9cb),
      Species.hen => (0xfff3e4cc, 0xffc76354, 0xfff4ddca),
      Species.jaguar => (0xffe8ad4e, 0xff8b5129, 0xfff3e3aa),
      Species.meerkat => (0xffb98b68, 0xff785139, 0xffeddabc),
      Species.panda => (0xfffbf6ea, 0xff434551, 0xffdce8d5),
      Species.monkey => (0xffa46a50, 0xff714233, 0xffead6de),
      Species.rabbit => (0xffede4d8, 0xffb68b93, 0xffe4dcec),
      Species.capybara => (0xffa9774d, 0xff755038, 0xffe8e1b6),
      Species.fox => (0xffdf7645, 0xff864839, 0xffefdbcd),
    };
    final fur = Color(coat);
    final dark = Color(accent);
    canvas.save();
    canvas.scale(size.width / 128, size.height / 128);

    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          Paint()..color = color,
        );
    void shape(List<Offset> points, Color color) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, Paint()..color = color);
    }

    oval(64, 65, 113, 113, Color(background));
    oval(64, 111, 77, 10, _ink.withValues(alpha: .13));
    if (species == Species.bird || species == Species.hen) {
      if (species == Species.hen) {
        oval(62, 36, 13, 20, dark);
        oval(72, 34, 13, 23, dark);
        oval(82, 38, 12, 17, dark);
      } else {
        shape([
          const Offset(62, 47),
          const Offset(65, 28),
          const Offset(77, 44),
        ], dark);
      }
      shape([
        const Offset(47, 79),
        const Offset(18, 59),
        const Offset(27, 88),
      ], dark);
      oval(57, 83, 64, 39, fur);
      oval(51, 84, 33, 17, species == Species.bird ? dark : _cream);
      oval(77, 63, 50, 47, fur);
      if (species == Species.hen) oval(88, 79, 14, 16, dark);
      shape([
        const Offset(91, 58),
        const Offset(112, 67),
        const Offset(93, 73),
      ], const Color(0xffdb8b43));
      oval(82, 59, 9, 11, _ink);
      oval(84, 57, 3, 3, Colors.white);
      oval(77, 70, 10, 6, _pink);
      oval(53, 106, 15, 5, const Color(0xffdb8b43));
      oval(75, 106, 15, 5, const Color(0xffdb8b43));
      canvas.restore();
      return;
    }

    if (species == Species.rabbit) {
      for (final x in [50.0, 78.0]) {
        oval(x, 36, 20, 43, fur);
        oval(x, 35, 8, 30, _pink);
      }
    } else if (species == Species.cat || species == Species.fox) {
      shape([
        const Offset(27, 64),
        const Offset(27, 31),
        const Offset(54, 51),
      ], fur);
      shape([
        const Offset(73, 51),
        const Offset(101, 31),
        const Offset(101, 64),
      ], fur);
      shape([
        const Offset(33, 51),
        const Offset(33, 39),
        const Offset(44, 50),
      ], _pink);
      shape([
        const Offset(84, 50),
        const Offset(95, 39),
        const Offset(95, 51),
      ], _pink);
    } else {
      final floppy = species == Species.dog;
      final earsAt = floppy
          ? 65.0
          : species == Species.monkey
          ? 62.0
          : 46.0;
      for (final x in [34.0, 94.0]) {
        oval(x, earsAt, floppy ? 22 : 27, floppy ? 50 : 26, dark);
        if (!floppy && species != Species.panda) oval(x, earsAt, 13, 13, _pink);
      }
    }

    oval(64, 96, species == Species.meerkat ? 40 : 55, 31, fur);
    if (species == Species.fox || species == Species.dog) {
      oval(64, 97, 30, 25, _cream);
    }
    final broad = species == Species.capybara;
    oval(64, 68, broad ? 77 : 69, species == Species.meerkat ? 48 : 56, fur);
    if (species == Species.monkey) {
      oval(54, 67, 29, 32, _cream);
      oval(74, 67, 29, 32, _cream);
    }
    if (species == Species.panda || species == Species.meerkat) {
      oval(50, 66, 19, 22, dark);
      oval(78, 66, 19, 22, dark);
    }
    if (species == Species.jaguar) {
      for (final (x, y) in [
        (43.0, 53.0),
        (54.0, 48.0),
        (74.0, 48.0),
        (85.0, 53.0),
        (34.0, 67.0),
        (93.0, 67.0),
        (40.0, 79.0),
        (89.0, 79.0),
      ]) {
        oval(x, y, 8, 6, dark);
        oval(x + 1, y - 1, 3, 2, fur);
      }
    }
    if (species == Species.cat) {
      for (final x in [55.0, 64.0, 73.0]) {
        oval(x, 48, 4, 10, dark);
      }
    }
    oval(
      64,
      broad ? 79 : 78,
      broad ? 52 : 37,
      broad ? 27 : 22,
      broad ? dark : _cream,
    );
    for (final x in [51.0, 77.0]) {
      oval(x, 65, 9, 11, _ink);
      oval(x + 1, 63, 3, 3, Colors.white);
    }
    oval(
      64,
      76,
      species == Species.rabbit ? 7 : 10,
      6,
      species == Species.rabbit ? _pink : _ink,
    );
    canvas.drawArc(
      const Rect.fromLTWH(59, 77, 10, 8),
      .18,
      2.78,
      false,
      Paint()
        ..color = _ink
        ..strokeWidth = 1.3
        ..style = PaintingStyle.stroke,
    );
    if (species == Species.cat ||
        species == Species.rabbit ||
        species == Species.fox) {
      for (final x in [43.0, 85.0]) {
        oval(x, 76, 11, 5, _pink);
      }
    }
    oval(48, 105, 19, 10, fur);
    oval(80, 105, 19, 10, fur);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PetPainter oldDelegate) =>
      oldDelegate.species != species;
}
