import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'pet_portrait.dart';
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
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();
  PetStore? _store;
  Pet? _pet;
  Species? _selection;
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

  Future<void> _arrive() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      final pet = Pet(name: _name.text.trim(), species: _selection!);
      await _store!.save(pet);
      if (!mounted) return;
      setState(() {
        _pet = pet;
        _selection = null;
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
          _selection = null;
          _careCount = 0;
        });
      }
    }, strings.storageError);
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pet;
    final selected = _selection;
    return PopScope(
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selected != null && !_busy) _backToGallery();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _cream,
          title: Text(
            strings.title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          leading: _selection != null
              ? IconButton(
                  tooltip: strings.edit,
                  icon: const BackButtonIcon(),
                  onPressed: _busy ? null : _backToGallery,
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
                      key: ValueKey((selected, pet != null)),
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
                          : selected != null
                          ? _preview(selected)
                          : _gallery(),
                    ),
                  ),
                ),
              ),
            ],
          ),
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

  void _backToGallery() {
    setState(() {
      _selection = null;
      _name.clear();
    });
  }

  List<Widget> _gallery() => [
    _heading(strings.welcome),
    const SizedBox(height: 10),
    Text(strings.intro, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 20),
    LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 22;
        final width = constraints.maxWidth;
        final columns = switch (width) {
          >= 440 when !largeText => 3,
          >= 275 when !largeText => 2,
          _ => 1,
        };
        const gap = 12.0;
        final tileWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final species in Species.values)
              SizedBox(width: tileWidth, child: _galleryCard(species)),
          ],
        );
      },
    ),
  ];

  Widget _galleryCard(Species species) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    color: const Color(0xfff3e9d7),
    child: InkWell(
      onTap: _busy ? null : () => setState(() => _selection = species),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          children: [
            SizedBox(height: 96, child: PetPortrait(species: species)),
            const SizedBox(height: 4),
            Text(
              species.label(strings),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _preview(Species species) => [
    _heading(species.label(strings)),
    const SizedBox(height: 20),
    Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: PetPortrait(species: species),
      ),
    ),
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
    const SizedBox(height: 16),
    _button(strings.arrive, Icons.home_outlined, _arrive),
    TextButton(
      onPressed: _busy ? null : _backToGallery,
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
                    child: PetPortrait(
                      species: pet.species,
                      previousArt: pet.art,
                    ),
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
