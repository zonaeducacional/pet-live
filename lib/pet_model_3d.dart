import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'pet_store.dart';

/// A low-poly model drawn with a small perspective renderer. Coordinates are
/// in model space, with Y up and the positive Z axis facing the camera.
class PetModel3D extends StatelessWidget {
  const PetModel3D({
    super.key,
    required this.species,
    required this.yaw,
    required this.phase,
    required this.progress,
    required this.action,
    required this.sleeping,
  });

  final Species species;
  final double yaw;
  final double phase;
  final double progress;
  final PetAction? action;
  final bool sleeping;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: RepaintBoundary(child: CustomPaint(painter: _PetModelPainter(this))),
  );
}

class _PetModelPainter extends CustomPainter {
  const _PetModelPainter(this.pose);

  final PetModel3D pose;
  static const _caramel = Color(0xffc67832);
  static const _gold = Color(0xffe4a052);
  static const _ear = Color(0xff9b502a);
  static const _cream = Color(0xffffe1aa);
  static const _nose = Color(0xff39271f);
  static const _eye = Color(0xff2e2019);

  @override
  void paint(Canvas canvas, Size size) {
    final painter = _Perspective(
      size,
      pose.yaw,
      pose.species == Species.rabbit ? .30 : .345,
    );
    switch (pose.species) {
      case Species.dog:
        _drawDog(painter);
      case Species.bird:
      case Species.hen:
        _drawBird(painter, hen: pose.species == Species.hen);
      case Species.panda:
      case Species.monkey:
      case Species.meerkat:
        _drawUpright(painter);
      default:
        _drawQuadruped(painter);
    }
    painter.draw(canvas);
  }

  double _amount(PetAction action) =>
      pose.action == action ? math.sin(pose.progress * math.pi) : 0;

  void _drawDog(_Perspective painter) {
    final sleeping = pose.sleeping;
    final phase = pose.phase * math.pi * 2;
    final beat = math.sin(pose.progress * math.pi);
    final care = pose.action == PetAction.care ? beat : 0.0;
    final feed = pose.action == PetAction.feed ? beat : 0.0;
    final play = pose.action == PetAction.play ? beat : 0.0;
    final breath = sleeping ? 0.0 : .024 * math.sin(phase);
    final crouch = sleeping ? .40 : 0.0;

    painter.oval(
      _V(0, 1.05 - crouch, -.33),
      _V(.61, .69 + breath, .91),
      _caramel,
    );
    painter.oval(_V(0, 1.16 - crouch, .16), _V(.56, .66 + breath, .65), _gold);
    painter.oval(_V(0, 1.06 - crouch, .63), const _V(.31, .47, .22), _cream);

    for (final side in [-1.0, 1.0]) {
      final step = play * .28 * math.sin(pose.progress * math.pi * 4) * side;
      painter.oval(
        _V(side * .44, .70 - crouch / 2, -.67),
        _V(.27, .47 - crouch / 2, .42),
        _caramel,
      );
      painter.segment(
        _V(side * .36, .96 - crouch, .34),
        _V(side * .38, .16, .48 + step),
        .155,
        _gold,
      );
      painter.oval(
        _V(side * .45, .14, -.60 - step),
        const _V(.20, .14, .28),
        _caramel,
      );
      painter.oval(
        _V(side * .38, .13, .60 + step),
        const _V(.182, .13, .25),
        _cream,
      );
    }

    final wag = sleeping ? 0.0 : math.sin(phase + care * 10 + play * 7);
    final swing = (.16 + .40 * care + .21 * play) * wag;
    final tailBase = _V(0, 1.24 - crouch, -.98);
    final tailMiddle = _V(swing * .42, 1.43 - crouch, -1.32);
    final tailTop = _V(swing, (sleeping ? 1.42 : 1.94) - crouch, -1.47);
    painter.segment(tailBase, tailMiddle, .145, _caramel);
    painter.segment(tailMiddle, tailTop, .105, _caramel);
    painter.oval(tailTop, const _V(.10, .13, .10), _cream);

    final dip = feed * (.60 + .07 * math.sin(pose.progress * math.pi * 8));
    final head = _V(0, 1.96 - dip - crouch, .34 + dip * .48);
    final tilt =
        care * .23 + play * .10 * math.sin(pose.progress * math.pi * 4);
    void face(_V at, _V scale, Color color, {double roll = 0}) {
      painter.oval(head + at.roll(tilt), scale, color, roll: roll + tilt);
    }

    face(const _V(0, 0, 0), const _V(.58, .53, .54), _gold);
    for (final side in [-1.0, 1.0]) {
      final earTilt = side * (.31 + play * .14);
      face(
        _V(side * .51, -.03, .02),
        const _V(.215, .43, .22),
        _ear,
        roll: earTilt,
      );
      face(
        _V(side * .59, -.09, .15),
        const _V(.135, .30, .126),
        _caramel,
        roll: earTilt,
      );
      face(
        _V(side * .265, .12, .445),
        _V(.118, sleeping ? .024 : .129, .081),
        _eye,
      );
      if (!sleeping) {
        face(
          _V(side * .265 - .029, .159, .516),
          const _V(.038, .041, .022),
          Colors.white,
        );
      }
      face(
        _V(side * .27, .30, .407),
        const _V(.116, .039, .045),
        _cream,
        roll: -side * .18,
      );
    }
    face(const _V(0, -.243, .497), const _V(.367, .186, .272), _cream);
    face(const _V(0, -.127, .662), const _V(.301, .16, .245), _cream);
    face(const _V(0, -.071, .855), const _V(.176, .103, .109), _nose);
    face(
      const _V(-.042, -.040, .943),
      const _V(.057, .022, .013),
      const Color(0xffc79671),
    );
    if (care > .35 || play > .35) {
      face(
        const _V(0, -.307, .663),
        const _V(.108, .101, .076),
        const Color(0xffe68683),
      );
    }
  }

  void _drawQuadruped(_Perspective p) {
    final species = pose.species;
    final (fur, pale, dark, ears, snout, tail) = switch (species) {
      Species.cat => (
        const Color(0xff9c9aa6),
        const Color(0xffeae5df),
        const Color(0xff575565),
        .25,
        .20,
        .92,
      ),
      Species.jaguar => (
        const Color(0xffe7a332),
        const Color(0xffffe2a5),
        const Color(0xff402a22),
        .20,
        .26,
        .81,
      ),
      Species.fox => (
        const Color(0xffe87b33),
        const Color(0xffffe9ce),
        const Color(0xff51372b),
        .29,
        .39,
        .94,
      ),
      Species.rabbit => (
        const Color(0xffd0b7a5),
        const Color(0xffffe9d7),
        const Color(0xff9b7468),
        .58,
        .18,
        .14,
      ),
      _ => (
        const Color(0xffad764b),
        const Color(0xffd6a17b),
        const Color(0xff674936),
        .12,
        .48,
        .10,
      ),
    };
    final capybara = species == Species.capybara;
    final rabbit = species == Species.rabbit;
    final fox = species == Species.fox;
    final jaguar = species == Species.jaguar;
    final cat = species == Species.cat;
    final care = _amount(PetAction.care);
    final feed = _amount(PetAction.feed);
    final play = _amount(PetAction.play);
    final phase = pose.phase * 2 * math.pi;
    final rest = pose.sleeping ? .33 : 0.0;
    final breath = pose.sleeping ? 0.0 : .025 * math.sin(phase);
    final head = _V(
      0,
      (capybara ? 1.66 : 1.91) - rest - .45 * feed,
      .46 + .19 * feed,
    );
    final tilt = .23 * care;
    void face(_V at, _V scale, Color color, {double roll = 0}) =>
        p.oval(head + at.roll(tilt), scale, color, roll: roll + tilt);
    Color coat(_V unit) {
      if (jaguar) {
        return math.sin(16 * unit.x + 4 * unit.y) *
                    math.cos(17 * unit.z - 6 * unit.y) >
                .54
            ? dark
            : fur;
      }
      if (cat && math.sin(17 * unit.z + 5 * unit.y) > .35) {
        return Color.lerp(fur, dark, .56)!;
      }
      return fur;
    }

    p.oval(
      _V(0, .99 - rest, -.28),
      _V(capybara ? .65 : .56, .60 + breath, capybara ? 1.02 : .78),
      fur,
      coat: cat || jaguar ? coat : null,
    );
    if (!capybara) {
      p.oval(_V(0, 1.03 - rest, .29), const _V(.43, .47, .45), pale);
    }
    for (final side in [-1.0, 1.0]) {
      final step = play * .26 * math.sin(pose.progress * 4 * math.pi) * side;
      final paw = _V(.34 * side, .13, .42 + step);
      p.segment(
        _V(.33 * side, .84 - rest, .31),
        paw,
        capybara ? .16 : .127,
        fox ? dark : fur,
      );
      p.oval(
        paw + const _V(0, 0, .08),
        const _V(.16, .13, .21),
        fox ? dark : pale,
      );
      p.oval(
        _V(.41 * side, .57 - rest / 2, -.62),
        const _V(.24, .37, .33),
        fur,
      );
      p.oval(
        _V(.42 * side, .13, -.52 - step),
        const _V(.178, .13, .25),
        fox ? dark : fur,
      );
    }
    if (!capybara) {
      final swish = pose.sleeping
          ? 0.0
          : (.13 + .27 * care + .16 * play) * math.sin(phase + 6 * care);
      final base = _V(0, 1.04 - rest, -.89);
      final bend = base + _V(swish, tail * (fox ? .26 : .58), -.48 * tail);
      final tip = bend + _V(swish, tail * .51, -.39 * tail);
      if (rabbit) {
        p.oval(base + const _V(0, .02, -.15), const _V(.23, .22, .23), pale);
      } else {
        p.segment(base, bend, fox ? .24 : .118, fur);
        p.segment(bend, tip, fox ? .22 : .091, fox ? pale : fur);
      }
    }

    face(
      const _V(0, 0, 0),
      _V(capybara ? .60 : .52, capybara ? .43 : .46, .48),
      fur,
    );
    for (final side in [-1.0, 1.0]) {
      final earX = side * (capybara ? .43 : .34);
      final earY = .30 + ears * .50;
      final lean = -side * ((fox ? .47 : .24) + play * .15);
      face(
        _V(earX, earY, -.02),
        _V(
          rabbit
              ? .15
              : fox
              ? .22
              : .19,
          ears,
          .13,
        ),
        fox ? dark : fur,
        roll: lean,
      );
      face(
        _V(earX, earY, .087),
        _V(rabbit ? .088 : .11, ears * .66, .059),
        rabbit || cat ? const Color(0xffe9a5a1) : pale,
        roll: lean,
      );
      final eyeX = side * .255;
      face(
        _V(eyeX, .08, .401),
        _V(.095, pose.sleeping ? .020 : .110, .067),
        _eye,
      );
      if (!pose.sleeping) {
        face(
          _V(eyeX - .021, .115, .457),
          const _V(.032, .034, .016),
          Colors.white,
        );
      }
      if (jaguar) {
        for (final (dx, y, z) in [
          (.40, .22, .28),
          (.20, .30, .31),
          (.39, -.02, .29),
        ]) {
          face(_V(side * dx, y, z), const _V(.052, .052, .052), dark);
        }
      }
    }
    face(
      _V(0, -.14, .49 + snout * .21),
      _V(capybara ? .37 : .28, .20, snout),
      pale,
    );
    if (capybara) {
      for (final side in [-1.0, 1.0]) {
        face(_V(side * .15, -.075, .985), const _V(.058, .037, .029), dark);
      }
    } else {
      face(
        _V(0, -.10, .51 + snout * 1.18),
        _V(rabbit ? .083 : .116, .068, .061),
        rabbit ? const Color(0xffac6d77) : _nose,
      );
    }
  }

  void _drawUpright(_Perspective p) {
    final panda = pose.species == Species.panda;
    final monkey = pose.species == Species.monkey;
    final (fur, pale, dark) = switch (pose.species) {
      Species.panda => (
        const Color(0xffeee8d8),
        const Color(0xfffff8ea),
        const Color(0xff383642),
      ),
      Species.monkey => (
        const Color(0xffa56640),
        const Color(0xffebbc8f),
        const Color(0xff704130),
      ),
      _ => (
        const Color(0xffc0955f),
        const Color(0xffecd2a2),
        const Color(0xff78543d),
      ),
    };
    final care = _amount(PetAction.care);
    final feed = _amount(PetAction.feed);
    final play = _amount(PetAction.play);
    final phase = pose.phase * math.pi * 2;
    final rest = pose.sleeping ? .38 : 0.0;
    p.oval(
      _V(0, 1.03 - rest, -.12),
      _V(
        panda
            ? .66
            : monkey
            ? .49
            : .36,
        .79 + .02 * math.sin(phase),
        panda ? .59 : .44,
      ),
      fur,
    );
    p.oval(_V(0, .94 - rest, .29), _V(panda ? .44 : .29, .55, .23), pale);
    for (final side in [-1.0, 1.0]) {
      final waving = play * math.sin(pose.progress * 4 * math.pi) * side;
      final hand = _V(
        side * (.53 + play * .18),
        .65 - rest + .49 * waving + feed * .4,
        .38 + feed * .15,
      );
      p.segment(
        _V(side * .40, 1.32 - rest, 0),
        hand,
        panda ? .21 : .13,
        panda ? dark : fur,
      );
      p.oval(hand, const _V(.148, .15, .15), panda ? dark : pale);
      p.oval(
        _V(side * .33, .17, .17),
        _V(panda ? .22 : .17, .17, .30),
        panda ? dark : fur,
      );
    }
    if (!panda) {
      final sway =
          (pose.sleeping ? 0.0 : .21 + .23 * care) * math.sin(phase + 5 * care);
      final base = _V(0, .63 - rest / 2, -.44);
      final bend = _V(sway, monkey ? .68 : .37, -.90);
      final tip = _V(
        sway + .20,
        monkey ? 1.43 - rest : .23,
        monkey ? -1.02 : -1.22,
      );
      p.segment(base, bend, .118, fur);
      p.segment(bend, tip, .082, dark);
      if (monkey) {
        p.segment(tip, tip + const _V(.28, .09, .15), .077, dark);
      }
    }
    final head = _V(0, 1.97 - rest - feed * .39, .22 + .15 * feed);
    final tilt = care * .24;
    void face(_V at, _V scale, Color color) =>
        p.oval(head + at.roll(tilt), scale, color, roll: tilt);
    face(const _V(0, 0, 0), _V(panda ? .60 : .49, .51, .45), fur);
    if (monkey) {
      face(const _V(0, -.03, .327), const _V(.40, .40, .20), pale);
    }
    for (final side in [-1.0, 1.0]) {
      final earX = side * (panda ? .445 : .475);
      final earY = panda
          ? .39
          : monkey
          ? .02
          : .29;
      face(
        _V(earX, earY, -.02),
        _V(panda ? .186 : .162, .183, .128),
        panda ? dark : fur,
      );
      if (!panda) {
        face(_V(earX, earY, .082), const _V(.104, .112, .048), pale);
      }
      final eyeX = side * .217;
      if (!monkey) {
        face(_V(eyeX, .055, .405), _V(.161, panda ? .189 : .120, .090), dark);
      }
      face(
        _V(eyeX, .080, monkey ? .516 : .478),
        _V(.090, pose.sleeping ? .019 : .089, .059),
        _eye,
      );
      if (!pose.sleeping) {
        face(
          _V(eyeX - .019, .106, monkey ? .562 : .526),
          const _V(.027, .027, .014),
          Colors.white,
        );
      }
    }
    face(const _V(0, -.156, .408), _V(monkey ? .25 : .275, .171, .194), pale);
    face(const _V(0, -.102, .592), _V(monkey ? .084 : .129, .067, .051), _nose);
  }

  void _drawBird(_Perspective p, {required bool hen}) {
    final (body, chest, feathers, beak) = hen
        ? (
            const Color(0xffe9cb9a),
            const Color(0xffffe9c4),
            const Color(0xffb37d49),
            const Color(0xffefaa41),
          )
        : (
            const Color(0xff54a9c4),
            const Color(0xffcce7ed),
            const Color(0xff367695),
            const Color(0xffd6a56b),
          );
    final care = _amount(PetAction.care);
    final feed = _amount(PetAction.feed);
    final play = _amount(PetAction.play);
    final phase = pose.phase * math.pi * 2;
    final rest = pose.sleeping ? .37 : 0.0;
    p.oval(_V(0, 1.00 - rest, -.06), _V(hen ? .61 : .48, .66, .65), body);
    p.oval(_V(0, 1.02 - rest, .39), const _V(.38, .48, .28), chest);
    for (final side in [-1.0, 1.0]) {
      final flutter = play * math.sin(pose.progress * math.pi * 7);
      p.oval(
        _V(side * (.43 + .21 * play), 1.04 - rest + .32 * flutter, -.17),
        _V(.22, .43, .45),
        feathers,
        roll: -side * (.13 + 1.15 * flutter),
      );
      final foot = _V(side * .24, .105, .13 + play * side * .16);
      p.segment(_V(side * .22, .55 - rest, .11), foot, .067, beak);
      p.oval(foot + const _V(0, 0, .10), const _V(.125, .075, .225), beak);
    }
    for (final x in [-.16, 0.0, .16]) {
      final splay = (pose.sleeping ? 0.0 : .08 * math.sin(phase)) + x;
      p.segment(
        _V(x / 2, .99 - rest, -.48),
        _V(splay, (hen ? 1.66 : 1.09) - rest, hen ? -.97 : -1.08),
        hen ? .14 : .093,
        feathers,
      );
    }
    final head = _V(
      0,
      (hen ? 1.85 : 1.73) - rest - .50 * feed,
      .34 + .22 * feed,
    );
    final tilt = care * .24;
    void face(_V at, _V scale, Color color) =>
        p.oval(head + at.roll(tilt), scale, color, roll: tilt);
    face(const _V(0, 0, 0), _V(hen ? .39 : .44, .41, .40), body);
    for (final side in [-1.0, 1.0]) {
      final eyeX = .236 * side;
      face(
        _V(eyeX, .075, .305),
        _V(.095, pose.sleeping ? .022 : .109, .072),
        _eye,
      );
      if (!pose.sleeping) {
        face(
          _V(eyeX - .02, .107, .362),
          const _V(.028, .029, .016),
          Colors.white,
        );
      }
    }
    face(const _V(0, -.09, .413), const _V(.153, .112, .207), beak);
    if (hen) {
      const comb = Color(0xffcf5147);
      face(const _V(0, -.244, .358), const _V(.095, .13, .093), comb);
      for (final (y, z) in [(.45, .16), (.51, .04), (.44, -.11)]) {
        face(_V(0, y, z), const _V(.089, .155, .103), comb);
      }
    }
  }

  @override
  bool shouldRepaint(_PetModelPainter old) =>
      pose.species != old.pose.species ||
      pose.yaw != old.pose.yaw ||
      pose.phase != old.pose.phase ||
      pose.progress != old.pose.progress ||
      pose.action != old.pose.action ||
      pose.sleeping != old.pose.sleeping;
}

class _V {
  const _V(this.x, this.y, this.z);

  final double x, y, z;

  _V operator +(_V other) => _V(x + other.x, y + other.y, z + other.z);
  _V operator -(_V other) => _V(x - other.x, y - other.y, z - other.z);
  _V operator *(double scalar) => _V(x * scalar, y * scalar, z * scalar);
  double dot(_V other) => x * other.x + y * other.y + z * other.z;
  _V cross(_V other) => _V(
    y * other.z - z * other.y,
    z * other.x - x * other.z,
    x * other.y - y * other.x,
  );
  double get length => math.sqrt(dot(this));
  _V normalized() => this * (1 / length);
  _V roll(double angle) => _V(
    x * math.cos(angle) - y * math.sin(angle),
    x * math.sin(angle) + y * math.cos(angle),
    z,
  );
}

class _Perspective {
  _Perspective(this.size, double yaw, this.zoom)
    : _sin = math.sin(yaw),
      _cos = math.cos(yaw);

  final Size size;
  final double zoom;
  final double _sin, _cos;
  final _faces = <(_Vertex, _Vertex, _Vertex, double)>[];
  static const _cameraDistance = 7.0;
  static const _right = _V(1, 0, 0);
  static const _up = _V(0, 1, 0);
  static const _forward = _V(0, 0, 1);
  static final _light = const _V(-.55, .76, .54).normalized();

  static const _rings = 8;
  static const _slices = 12;
  static final _sphere = [
    for (var ring = 0; ring <= _rings; ring++)
      for (var slice = 0; slice < _slices; slice++)
        _onSphere(ring * math.pi / _rings, slice * math.pi * 2 / _slices),
  ];
  static _V _onSphere(double latitude, double longitude) => _V(
    math.sin(latitude) * math.cos(longitude),
    math.cos(latitude),
    math.sin(latitude) * math.sin(longitude),
  );

  _V _view(_V point) {
    final x = point.x * _cos + point.z * _sin;
    final depth = point.z * _cos - point.x * _sin;
    // Camera looks down a little, so the paws sit on a visible ground plane.
    return _V(x, point.y * .985 - depth * .172, depth * .985 + point.y * .172);
  }

  void oval(
    _V center,
    _V scale,
    Color color, {
    double roll = 0,
    Color Function(_V)? coat,
  }) => _ellipsoid(
    center,
    scale,
    color,
    _right.roll(roll),
    _up.roll(roll),
    _forward,
    coat,
  );

  void segment(_V start, _V end, double radius, Color color) {
    final axis = end - start;
    final up = axis.normalized();
    final reference = up.x.abs() > .9 ? _forward : _right;
    final forward = reference.cross(up).normalized();
    final right = up.cross(forward);
    _ellipsoid(
      (start + end) * .5,
      _V(radius, axis.length / 2 + radius * .65, radius),
      color,
      right,
      up,
      forward,
      null,
    );
  }

  void _ellipsoid(
    _V center,
    _V scale,
    Color color,
    _V right,
    _V up,
    _V forward,
    Color Function(_V)? coat,
  ) {
    final basisX = _view(right);
    final basisY = _view(up);
    final basisZ = _view(forward);
    final origin = _view(center - const _V(0, 1.30, 0));
    final extent = size.shortestSide * zoom;
    final vertices = [
      for (final n in _sphere)
        _project(
          origin,
          basisX,
          basisY,
          basisZ,
          scale,
          n,
          extent,
          coat?.call(n) ?? color,
        ),
    ];
    for (var ring = 0; ring < _rings; ring++) {
      for (var slice = 0; slice < _slices; slice++) {
        final next = (slice + 1) % _slices;
        final a = vertices[ring * _slices + slice];
        final b = vertices[(ring + 1) * _slices + slice];
        final c = vertices[(ring + 1) * _slices + next];
        final d = vertices[ring * _slices + next];
        if (ring > 0) _triangle(a, b, d);
        if (ring < _rings - 1) _triangle(b, c, d);
      }
    }
  }

  _Vertex _project(
    _V origin,
    _V x,
    _V y,
    _V z,
    _V scale,
    _V unit,
    double extent,
    Color base,
  ) {
    final p =
        origin +
        x * (unit.x * scale.x) +
        y * (unit.y * scale.y) +
        z * (unit.z * scale.z);
    final normal =
        (x * (unit.x / scale.x) +
                y * (unit.y / scale.y) +
                z * (unit.z / scale.z))
            .normalized();
    final factor = extent * _cameraDistance / (_cameraDistance - p.z);
    final illumination = .55 + .45 * math.max(0, normal.dot(_light));
    return _Vertex(
      Offset(size.width / 2 + p.x * factor, size.height * .49 - p.y * factor),
      p.z,
      Color.from(
        alpha: 1,
        red: base.r * illumination,
        green: base.g * illumination,
        blue: base.b * illumination,
      ),
    );
  }

  void _triangle(_Vertex a, _Vertex b, _Vertex c) {
    final ab = b.point - a.point;
    final ac = c.point - a.point;
    if (ab.dx * ac.dy - ab.dy * ac.dx <= 0) return;
    _faces.add((a, b, c, a.depth + b.depth + c.depth));
  }

  void draw(Canvas canvas) {
    _faces.sort((a, b) => a.$4.compareTo(b.$4));
    final points = <Offset>[];
    final colors = <Color>[];
    for (final (a, b, c, _) in _faces) {
      points
        ..add(a.point)
        ..add(b.point)
        ..add(c.point);
      colors
        ..add(a.color)
        ..add(b.color)
        ..add(c.color);
    }
    final mesh = ui.Vertices(ui.VertexMode.triangles, points, colors: colors);
    canvas.drawVertices(mesh, BlendMode.src, Paint());
    mesh.dispose();
  }
}

class _Vertex {
  const _Vertex(this.point, this.depth, this.color);
  final Offset point;
  final double depth;
  final Color color;
}
