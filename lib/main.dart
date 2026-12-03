import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'pet_activity.dart';
import 'pet_clearing.dart';
import 'pet_portrait.dart';
import 'pet_scene.dart';
import 'background_music.dart';
import 'l10n/app_localizations.dart';
import 'pet_footer.dart';
import 'pet_store.dart';

void main() => runApp(const PetApp());

const _cream = Color(0xfffaf3e6);
const _clearingBackground = Color(0xffedf3e8);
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
  List<Pet> _pets = [];
  int? _openIndex;
  bool _adopting = false;
  bool _showCollection = false;
  String _caregiverName = '';

  Pet? get _pet =>
      _openIndex == null ? null : _pets[_openIndex!].at(DateTime.now());
  Species? _selection;
  bool _busy = true;
  bool _storageError = false;
  bool _activityOpen = false;
  Timer? _routineTimer;
  late final AppLifecycleListener _lifecycle;
  (PetAction, int)? _reaction;

  AppLocalizations get strings => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshRoutineNotice);
    _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _routineTimer?.cancel();
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _storageError = false;
    });
    var firstVisit = false;
    try {
      final directory = await _platform.invokeMethod<String>('directory');
      final store = PetStore(Directory(directory!));
      final pets = await store.load();
      final caregiver = await store.loadCaregiver();
      firstVisit = !await store.hasCaregiverChoice();
      if (!mounted) return;
      setState(() {
        _store = store;
        _pets = pets;
        _caregiverName = caregiver;
        _openIndex = null;
      });
      _scheduleRoutineNotice();
    } catch (_) {
      if (mounted) setState(() => _storageError = true);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (firstVisit && !_storageError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_editCaregiver(firstVisit: true));
      });
    }
  }

  void _scheduleRoutineNotice() {
    _routineTimer?.cancel();
    final now = DateTime.now();
    DateTime? next;
    for (final stored in _pets) {
      final pet = stored.at(now);
      for (final deadline in [
        pet.nextMealAt,
        pet.nextCompanyAt,
        pet.nextSleepAt,
        pet.wakeAt,
      ]) {
        if (deadline != null &&
            deadline.isAfter(now) &&
            (next == null || deadline.isBefore(next))) {
          next = deadline;
        }
      }
    }
    if (next == null) return;
    _routineTimer = Timer(next.difference(now), _refreshRoutineNotice);
  }

  void _refreshRoutineNotice() {
    if (!mounted) return;
    setState(() {});
    _scheduleRoutineNotice();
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

  Future<void> _editCaregiver({bool firstVisit = false}) async {
    var draft = _caregiverName;
    final name = await showDialog<String>(
      context: context,
      barrierDismissible: !firstVisit,
      builder: (context) => AlertDialog(
        title: Text(
          firstVisit ? strings.firstVisitTitle : strings.caregiverName,
        ),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (firstVisit) Text(strings.firstVisitDescription),
            TextFormField(
              initialValue: _caregiverName,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: strings.yourName),
              onChanged: (value) => draft = value,
              onFieldSubmitted: (value) => Navigator.pop(context, value.trim()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, firstVisit ? '' : null),
            child: Text(firstVisit ? strings.skipCaregiver : strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draft.trim()),
            child: Text(strings.saveName),
          ),
        ],
      ),
    );
    if (!mounted || (!firstVisit && (name == null || name == _caregiverName))) {
      return;
    }
    final savedName = name ?? '';
    await _run(() async {
      await _store!.saveCaregiver(savedName);
      if (mounted) setState(() => _caregiverName = savedName);
    }, strings.storageError);
  }

  Future<void> _configureReminder() async {
    try {
      final minutes = await _platform.invokeMethod<int>('reminderTime');
      final exact =
          await _platform.invokeMethod<bool>('reminderExactAccess') == true;
      if (!mounted) return;
      final choice = await showDialog<String>(
        context: context,
        builder: (context) {
          final time = minutes == null
              ? null
              : TimeOfDay(
                  hour: minutes ~/ 60,
                  minute: minutes % 60,
                ).format(context);
          return AlertDialog(
            title: Text(strings.reminder),
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (time == null)
                  Text(strings.reminderOff)
                else if (exact)
                  Text(strings.reminderOn(time))
                else
                  Text(strings.reminderApproximate(time)),
                const SizedBox(height: 12),
                Text(strings.reminderWhenNeeded),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, 'test'),
                child: Text(strings.testReminderSound),
              ),
              if (minutes != null && !exact)
                TextButton(
                  onPressed: () => Navigator.pop(context, 'exact'),
                  child: Text(strings.allowExactReminder),
                ),
              if (minutes != null)
                TextButton(
                  onPressed: () => Navigator.pop(context, 'disable'),
                  child: Text(strings.disableReminder),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(context, 'time'),
                child: Text(strings.chooseReminderTime),
              ),
            ],
          );
        },
      );
      if (!mounted || choice == null) return;
      switch (choice) {
        case 'test':
          await _testReminderSound();
          return;
        case 'exact':
          await _openReminderSettings('requestExactReminder');
          return;
        case 'disable':
          await _platform.invokeMethod<bool>('setReminderTime', -1);
          if (mounted) _message(strings.reminderOff);
          return;
      }
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: minutes == null
            ? const TimeOfDay(hour: 18, minute: 0)
            : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      );
      if (!mounted || time == null) return;
      final enabled = await _platform.invokeMethod<bool>(
        'setReminderTime',
        time.hour * 60 + time.minute,
      );
      if (!mounted) return;
      if (enabled != true) {
        _message(strings.reminderPermission);
        return;
      }
      final exactNow =
          await _platform.invokeMethod<bool>('reminderExactAccess') == true;
      if (!mounted) return;
      final label = time.format(context);
      if (exactNow) {
        _message(strings.reminderOn(label));
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(strings.reminderApproximate(label)),
              action: SnackBarAction(
                label: strings.allowExactReminder,
                onPressed: () => _openReminderSettings('requestExactReminder'),
              ),
            ),
          );
      }
    } on PlatformException {
      if (mounted) _message(strings.reminderUnavailable);
    } on MissingPluginException {
      if (mounted) _message(strings.reminderUnavailable);
    }
  }

  Future<void> _testReminderSound() async {
    final status = await _platform.invokeMethod<String>('testReminderSound');
    if (!mounted) return;
    final feedback = switch (status) {
      'posted' => strings.reminderTestPosted,
      'silent' => strings.reminderTestSilent,
      _ => strings.reminderPermission,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(feedback),
          action: SnackBarAction(
            label: strings.reminderSoundSettings,
            onPressed: () => _openReminderSettings('reminderSoundSettings'),
          ),
        ),
      );
  }

  Future<void> _openReminderSettings(String method) async {
    try {
      await _platform.invokeMethod<void>(method);
    } on PlatformException {
      if (mounted) _message(strings.reminderUnavailable);
    } on MissingPluginException {
      if (mounted) _message(strings.reminderUnavailable);
    }
  }

  Future<void> _arrive() async {
    if (_busy || !_form.currentState!.validate()) return;
    final pet = Pet(
      name: _name.text.trim(),
      species: _selection!,
      adoptedAt: DateTime.now().toUtc(),
    );
    await _run(() async {
      final pets = [..._pets, pet];
      await _store!.save(pets);
      if (!mounted) return;
      setState(() {
        _pets = pets;
        _openIndex = pets.length - 1;
        _adopting = false;
        _showCollection = true;
        _selection = null;
        _name.clear();
      });
      _scheduleRoutineNotice();
    }, strings.storageError);
    if (mounted && identical(_pet, pet)) await _introducePet(pet);
  }

  Future<void> _introducePet(Pet pet) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        _caregiverName.isEmpty
            ? strings.petIntroduction(pet.name)
            : strings.personalPetIntroduction(_caregiverName, pet.name),
      ),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(pet.species.introduction(strings)),
          const SizedBox(height: 16),
          Text(
            strings.petCareTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(strings.petCareFood),
          const SizedBox(height: 8),
          Text(strings.petCareCompany),
          const SizedBox(height: 8),
          Text(strings.petCareRest),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.letsGo),
        ),
      ],
    ),
  );

  Future<void> _act(PetAction action, {int? petIndex}) => _run(() async {
    final index = petIndex ?? _openIndex!;
    final now = DateTime.now();
    final before = _pets[index].at(now);
    final pet = before.act(action, now);
    if (identical(before, pet)) return;
    final pets = [..._pets]..[index] = pet;
    await _store!.save(pets);
    if (!mounted) return;
    setState(() {
      _pets = pets;
      if (_openIndex == index) _reaction = (action, (_reaction?.$2 ?? 0) + 1);
    });
    _scheduleRoutineNotice();
    if (action == PetAction.care) unawaited(_playPetSound(pet.species));
    if (pet.stage != before.stage) {
      _message(strings.levelUp(_stageLabel(pet.stage)));
    }
  }, strings.storageError);

  Future<void> _playPetSound(Species species) async {
    try {
      await _platform.invokeMethod<void>('playPetSound', species.name);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<void> _playActivity(PetActivity activity) async {
    final pet = _pet;
    if (_busy || _activityOpen || pet == null || pet.sleeping) return;
    final index = _openIndex!;
    final stored = _pets[index];
    _activityOpen = true;
    final bool? finished;
    try {
      finished = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => PetActivityScreen(pet: pet, activity: activity),
        ),
      );
    } finally {
      _activityOpen = false;
    }
    if (mounted &&
        finished == true &&
        _openIndex == index &&
        identical(_pets[index], stored)) {
      await _act(PetAction.play);
    }
  }

  String _stageLabel(LifeStage stage) => switch (stage) {
    LifeStage.baby => strings.baby,
    LifeStage.young => strings.young,
    LifeStage.adult => strings.adult,
  };

  String _activityLabel(PetAction? action) => switch (action) {
    PetAction.care => strings.cared,
    PetAction.feed => strings.fed,
    PetAction.play => strings.played,
    PetAction.sleep => strings.sleeping,
    PetAction.wake => strings.awake,
    null => strings.firstCare,
  };

  Future<void> _remove() async {
    final index = _openIndex;
    if (_busy || index == null) return;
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
    if (!mounted || confirmed != true || _openIndex != index) return;
    await _run(() async {
      final pets = [..._pets]..removeAt(index);
      await _store!.save(pets);
      if (mounted) {
        setState(() {
          _pets = pets;
          _openIndex = null;
          _selection = null;
          _reaction = null;
        });
        _scheduleRoutineNotice();
      }
    }, strings.storageError);
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pet;
    final selected = _selection;
    final canGoBack =
        selected != null || pet != null || _adopting || _showCollection;
    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && canGoBack && !_busy) _goBack();
      },
      child: Scaffold(
        bottomNavigationBar: const PetFooter(),
        backgroundColor: canGoBack ? _cream : _clearingBackground,
        appBar: AppBar(
          backgroundColor: canGoBack ? _cream : _clearingBackground,
          scrolledUnderElevation: canGoBack ? null : 0,
          title: canGoBack
              ? Text(
                  strings.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                )
              : null,
          actions: [
            IconButton(
              tooltip: strings.caregiverName,
              onPressed: _busy || _storageError ? null : _editCaregiver,
              icon: const Icon(Icons.person_outline_rounded),
            ),
            IconButton(
              tooltip: strings.reminder,
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: _busy ? null : _configureReminder,
            ),
            const BackgroundMusic(),
          ],
          leading: canGoBack
              ? IconButton(
                  tooltip: selected != null
                      ? (_adopting ? strings.edit : strings.backToClearing)
                      : pet != null || (_adopting && _showCollection)
                      ? strings.backToPets
                      : strings.backToClearing,
                  icon: const BackButtonIcon(),
                  onPressed: _busy ? null : _goBack,
                )
              : _pets.isEmpty
              ? const Icon(Icons.pets_rounded, color: _clay)
              : IconButton(
                  tooltip: strings.myPets,
                  icon: const Icon(Icons.pets_rounded, color: _clay),
                  onPressed: _busy ? null : _openCollection,
                ),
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
                      key: ValueKey((
                        selected,
                        _openIndex,
                        _adopting,
                        _showCollection,
                      )),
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
                          : _adopting
                          ? _gallery()
                          : _showCollection
                          ? _collection()
                          : _clearing(),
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

  void _goBack() {
    if (_selection != null) {
      _backToGallery();
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      if (_openIndex != null) {
        _openIndex = null;
        _reaction = null;
      } else if (_adopting) {
        _adopting = false;
      } else {
        _showCollection = false;
      }
    });
  }

  void _openCollection() => setState(() => _showCollection = true);

  List<Widget> _clearing() => [
    if (_caregiverName.isNotEmpty) ...[
      Text(
        strings.caregiverGreeting(_caregiverName),
        style: Theme.of(context).textTheme.titleLarge,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 12),
    ],
    PetClearing(
      onSelect: _busy
          ? null
          : (species) => setState(() => _selection = species),
    ),
    const SizedBox(height: 14),
    if (_pets.isNotEmpty) ...[
      _button(strings.myPets, Icons.pets_rounded, _openCollection),
      const SizedBox(height: 6),
      TextButton(
        onPressed: _busy ? null : () => setState(() => _adopting = true),
        child: Text(strings.adoptAnother),
      ),
    ] else
      _button(
        strings.adoptPet,
        Icons.pets_rounded,
        () => setState(() => _adopting = true),
      ),
  ];

  List<Widget> _collection() => [
    _heading(strings.myPets),
    const SizedBox(height: 16),
    _button(
      strings.adoptAnother,
      Icons.add_rounded,
      () => setState(() => _adopting = true),
    ),
    const SizedBox(height: 12),
    for (final (index, pet) in _pets.indexed) _routineCard(pet, index),
  ];

  List<String> _needs(Pet pet, DateTime now) => [
    if (pet.sleeping)
      strings.sleeping
    else ...[
      if (pet.needsFood(now)) strings.hungry,
      if (pet.needsCompany(now)) strings.wantsCompany,
      if (pet.needsSleep(now)) strings.tired,
    ],
  ];

  Widget _routineCard(Pet stored, int index) {
    final now = DateTime.now();
    final pet = stored.at(now);
    final needs = _needs(pet, now);
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: SizedBox(
                width: 52,
                height: 52,
                child: PetPortrait(species: pet.species, previousArt: pet.art),
              ),
              title: Text(pet.name),
              subtitle: Text(needs.isEmpty ? strings.allWell : needs.join(' ')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _busy ? null : () => setState(() => _openIndex = index),
            ),
            if (!pet.sleeping)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Wrap(
                  spacing: 4,
                  children: [
                    _quickCare(strings.feed, PetAction.feed, index),
                    _quickCare(strings.care, PetAction.care, index),
                    _quickCare(strings.play, PetAction.play, index),
                    _quickCare(strings.sleep, PetAction.sleep, index),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _quickCare(String label, PetAction action, int index) => TextButton(
    onPressed: _busy ? null : () => _act(action, petIndex: index),
    child: Text(label),
  );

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
            _habitatPreview(species),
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

  Widget _habitatPreview(Species species) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: AspectRatio(
      aspectRatio: 1.45,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SpeciesHabitat(species: species),
          Align(
            alignment: const Alignment(0, .8),
            child: FractionallySizedBox(
              heightFactor: .85,
              child: PetPortrait(species: species),
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _preview(Species species) => [
    _heading(species.label(strings)),
    const SizedBox(height: 20),
    Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: _habitatPreview(species),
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
      child: Text(_adopting ? strings.edit : strings.backToClearing),
    ),
  ];

  List<Widget> _home(Pet pet) {
    final care = pet.lastCare?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final stage = pet.stage;
    final nextGoal = stage.nextGoal;
    final now = DateTime.now();
    final hungry = !pet.sleeping && pet.needsFood(now);
    final needs = pet.sleeping ? const <String>[] : _needs(pet, now);
    final activity = hungry && pet.lastAction == PetAction.feed
        ? null
        : _activityLabel(pet.lastAction);

    Widget action(String label, IconData icon, PetAction value) =>
        FilledButton.tonalIcon(
          onPressed: _busy || (pet.sleeping && value != PetAction.wake)
              ? null
              : () => _act(value),
          label: Text(label),
          icon: Icon(icon),
        );

    return [
      Text(
        pet.species.habitatLabel(strings),
        style: const TextStyle(
          color: _leaf,
          fontWeight: FontWeight.w700,
          letterSpacing: .4,
        ),
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          Expanded(child: _heading(pet.name)),
          IconButton(
            tooltip: strings.revisitIntroduction,
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: _busy ? null : () => _introducePet(pet),
          ),
        ],
      ),
      for (final need in needs)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(
              need,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _clay, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      const SizedBox(height: 12),
      PetScene(
        pet: pet,
        reaction: _reaction,
        onTap: _busy || pet.sleeping ? null : () => _act(PetAction.care),
      ),
      if (activity != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Semantics(
            liveRegion: true,
            child: Text(
              activity,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          action(strings.care, Icons.favorite_border_rounded, PetAction.care),
          action(strings.feed, Icons.restaurant_rounded, PetAction.feed),
          action(strings.play, Icons.sports_baseball_outlined, PetAction.play),
          if (pet.sleeping)
            action(strings.wake, Icons.wb_sunny_outlined, PetAction.wake)
          else
            action(strings.sleep, Icons.bedtime_outlined, PetAction.sleep),
        ],
      ),
      if (!pet.sleeping)
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _playActivity(PetActivity.fireflies),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(strings.fireflyGame),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _playActivity(PetActivity.toy),
              icon: const Icon(Icons.toys_rounded),
              label: Text(strings.toyGame),
            ),
          ],
        ),
      const SizedBox(height: 18),
      Text(_stageLabel(stage), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 5),
      if (nextGoal != null) ...[
        Text(strings.evolution(pet.carePoints, nextGoal)),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: pet.carePoints / nextGoal),
      ] else
        Text(strings.grown),
      if (care != null) ...[
        const SizedBox(height: 12),
        Text(
          strings.lastCare(
            localizations.formatCompactDate(care),
            localizations.formatTimeOfDay(TimeOfDay.fromDateTime(care)),
          ),
        ),
      ],
      const SizedBox(height: 14),
      TextButton(
        onPressed: _busy ? null : _goBack,
        child: Text(strings.backToPets),
      ),
      TextButton(
        onPressed: _busy ? null : _remove,
        child: Text(strings.remove),
      ),
    ];
  }
}
