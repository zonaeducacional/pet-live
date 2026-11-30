import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'imaging.dart';
import 'l10n/app_localizations.dart';
import 'pet_store.dart';

void main() => runApp(const PetApp());

const _cream = Color(0xfffaf3e6);
const _ink = Color(0xff253e34);
const _leaf = Color(0xff38664f);
const _clay = Color(0xffaa542d);

class PetApp extends StatelessWidget {
  const PetApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: _leaf,
      primary: _leaf,
      surface: _cream,
      onSurface: _ink,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.title,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(colorScheme: colors, scaffoldBackgroundColor: _cream),
      home: const PetScreen(),
    );
  }
}

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  static const _platform = MethodChannel('pet_virtual/storage');
  final _picker = ImagePicker();
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();
  PetStore? _store;
  Pet? _pet;
  PreparedPhoto? _photo;
  Uint8List? _art;
  Species _species = Species.dog;
  Framing _frame = (zoom: 1, x: .5, y: .5);
  bool _busy = true;
  bool _storageError = false;
  int _careCount = 0;

  AppLocalizations get strings => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _storageError = false;
    });
    try {
      final directory = await _platform.invokeMethod<String>('directory');
      final store = PetStore(Directory(directory!));
      final pet = await store.load();
      if (!mounted) return;
      setState(() {
        _store = store;
        _pet = pet;
      });
    } catch (_) {
      if (mounted) setState(() => _storageError = true);
    }
    if (Platform.isAndroid && !_storageError) {
      try {
        final restored = await _picker.retrieveLostData();
        for (final file in restored.files ?? <XFile>[]) {
          if (_pet == null && _photo == null && mounted) {
            await _readPhoto(file);
          } else {
            await _discardPickerCopy(file);
          }
        }
        if (restored.exception != null && mounted) _message(strings.photoError);
      } catch (_) {
        if (mounted) _message(strings.photoError);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action, String error) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _message(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discardPickerCopy(XFile file) =>
      _platform.invokeMethod<void>('discardPickerCopy', file.path);

  Future<void> _readPhoto(XFile file) async {
    try {
      if (await file.length() > 30 * 1024 * 1024) {
        throw const FormatException('Photo too large');
      }
      final photo = await compute(normalizePhoto, await file.readAsBytes());
      if (!mounted) return;
      setState(() {
        _photo = photo;
        _frame = (zoom: 1, x: .5, y: .5);
      });
    } finally {
      await _discardPickerCopy(file);
    }
  }

  Future<void> _pick() => _run(() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) await _readPhoto(file);
  }, strings.photoError);

  Future<void> _draw() => _run(() async {
    final art = await compute(drawPet, (photo: _photo!, frame: _frame));
    if (mounted) setState(() => _art = art);
  }, strings.drawError);

  Future<void> _arrive() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      final pet = Pet(name: _name.text.trim(), species: _species, art: _art!);
      await _store!.save(pet);
      if (!mounted) return;
      setState(() {
        _pet = pet;
        _photo = null;
        _art = null;
        _name.clear();
      });
    }, strings.storageError);
  }

  Future<void> _care() => _run(() async {
    final pet = _pet!.caredAt(DateTime.now());
    await _store!.save(pet);
    if (!mounted) return;
    setState(() {
      _pet = pet;
      _careCount++;
    });
    _message(strings.cared);
  }, strings.storageError);

  Future<void> _remove() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.remove),
        content: Text(strings.confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() async {
      await _store!.remove();
      if (mounted) {
        setState(() {
          _pet = null;
          _species = Species.dog;
          _careCount = 0;
        });
      }
    }, strings.storageError);
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pet;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _cream,
        title: Text(
          strings.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: _photo != null
            ? BackButton(
                onPressed: _busy
                    ? null
                    : () {
                        setState(() {
                          if (_art != null) {
                            _art = null;
                          } else {
                            _photo = null;
                            _name.clear();
                            _species = Species.dog;
                          }
                        });
                      },
              )
            : const Icon(Icons.pets_rounded, color: _clay),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_busy) const LinearProgressIndicator(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: ListView(
                    key: ValueKey((_photo != null, _art != null, pet != null)),
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                    children: _storageError
                        ? [
                            Text(strings.storageError),
                            FilledButton(
                              onPressed: _busy ? null : _load,
                              child: Text(strings.retry),
                            ),
                          ]
                        : _store == null
                        ? []
                        : pet != null
                        ? _home(pet)
                        : _art != null
                        ? _preview()
                        : _photo != null
                        ? _crop(_photo!)
                        : _welcome(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'serif',
      fontSize: 36,
      height: 1.08,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _button(String label, IconData icon, VoidCallback callback) =>
      FilledButton.icon(
        onPressed: _busy ? null : callback,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      );

  List<Widget> _welcome() => [
    Container(
      height: 210,
      decoration: BoxDecoration(
        color: const Color(0xffe1e7d5),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Center(
        child: CircleAvatar(
          radius: 62,
          backgroundColor: Color(0xfff6dfbe),
          child: Icon(Icons.pets_rounded, size: 68, color: _clay),
        ),
      ),
    ),
    const SizedBox(height: 28),
    _heading(strings.welcome),
    const SizedBox(height: 12),
    Text(strings.intro, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 24),
    _button(strings.pick, Icons.photo_library_outlined, _pick),
    const SizedBox(height: 14),
    Text(strings.privacy, textAlign: TextAlign.center),
  ];

  List<Widget> _crop(PreparedPhoto photo) {
    final crop = cropFor(photo.width, photo.height, _frame);
    return [
      _heading(strings.crop),
      const SizedBox(height: 10),
      Text(strings.cropHelp),
      const SizedBox(height: 18),
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = constraints.maxWidth / crop.size;
              return Stack(
                children: [
                  Positioned(
                    left: -crop.x * scale,
                    top: -crop.y * scale,
                    width: photo.width * scale,
                    height: photo.height * scale,
                    child: Image.memory(photo.bytes, fit: BoxFit.fill),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      const SizedBox(height: 12),
      _slider(strings.zoom, _frame.zoom, 1, 3, (value) {
        _frame = (zoom: value, x: _frame.x, y: _frame.y);
      }),
      if (photo.width > crop.size)
        _slider(strings.horizontal, _frame.x, 0, 1, (value) {
          _frame = (zoom: _frame.zoom, x: value, y: _frame.y);
        }),
      if (photo.height > crop.size)
        _slider(strings.vertical, _frame.y, 0, 1, (value) {
          _frame = (zoom: _frame.zoom, x: _frame.x, y: value);
        }),
      const SizedBox(height: 8),
      _button(strings.make, Icons.auto_fix_high, _draw),
    ];
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> update,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Semantics(
        label: label,
        child: Slider(
          value: value,
          min: min,
          max: max,
          onChanged: _busy ? null : (value) => setState(() => update(value)),
        ),
      ),
    ],
  );

  Widget _portrait(Uint8List bytes) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: AspectRatio(
      aspectRatio: 1,
      child: Image.memory(bytes, fit: BoxFit.cover),
    ),
  );

  List<Widget> _preview() => [
    _heading(strings.preview),
    const SizedBox(height: 20),
    _portrait(_art!),
    const SizedBox(height: 16),
    Form(
      key: _form,
      child: TextFormField(
        controller: _name,
        enabled: !_busy,
        maxLength: 30,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: strings.name,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? strings.missingName : null,
      ),
    ),
    SegmentedButton<Species>(
      segments: [
        ButtonSegment(value: Species.dog, label: Text(strings.dog)),
        ButtonSegment(value: Species.cat, label: Text(strings.cat)),
      ],
      selected: {_species},
      onSelectionChanged: _busy
          ? null
          : (value) => setState(() => _species = value.single),
    ),
    const SizedBox(height: 16),
    _button(strings.arrive, Icons.home_outlined, _arrive),
    TextButton(
      onPressed: _busy ? null : () => setState(() => _art = null),
      child: Text(strings.edit),
    ),
  ];

  List<Widget> _home(Pet pet) {
    final care = pet.lastCare?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    return [
      Text(
        strings.habitat,
        style: const TextStyle(
          color: _leaf,
          fontWeight: FontWeight.w700,
          letterSpacing: .4,
        ),
      ),
      const SizedBox(height: 6),
      _heading(pet.name),
      const SizedBox(height: 18),
      DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xffdbe6d4),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const _HabitatWindow(),
              const SizedBox(height: 8),
              Semantics(
                label: strings.care,
                button: true,
                child: GestureDetector(
                  onTap: _busy ? null : _care,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(_careCount),
                    tween: Tween(begin: _careCount == 0 ? 1 : .95, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: _portrait(pet.art),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      _button(strings.care, Icons.favorite_border_rounded, _care),
      const SizedBox(height: 12),
      Text(
        care == null
            ? strings.firstCare
            : strings.lastCare(
                localizations.formatCompactDate(care),
                localizations.formatTimeOfDay(TimeOfDay.fromDateTime(care)),
              ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 18),
      TextButton(
        onPressed: _busy ? null : _remove,
        child: Text(strings.remove),
      ),
    ];
  }
}

class _HabitatWindow extends StatelessWidget {
  const _HabitatWindow();

  @override
  Widget build(BuildContext context) {
    const frame = Color(0xff789782);
    return Container(
      width: 116,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xffeef4db),
        border: Border.all(color: frame, width: 3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Align(
            alignment: Alignment(-.55, -.08),
            child: Icon(Icons.wb_sunny_rounded, color: _clay, size: 24),
          ),
          const Align(
            alignment: Alignment(.55, .75),
            child: Icon(Icons.park_rounded, color: _leaf, size: 22),
          ),
          Container(width: 3, color: frame),
        ],
      ),
    );
  }
}
