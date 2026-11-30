import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';

class BackgroundMusic extends StatefulWidget {
  const BackgroundMusic({super.key});

  @override
  State<BackgroundMusic> createState() => _BackgroundMusicState();
}

class _BackgroundMusicState extends State<BackgroundMusic> {
  static const _platform = MethodChannel('pet_virtual/storage');
  bool? _muted;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final muted = await _platform.invokeMethod<bool>('musicMuted');
      if (mounted) setState(() => _muted = muted);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<void> _toggle() async {
    if (_saving || _muted == null) return;
    final muted = !_muted!;
    setState(() => _saving = true);
    try {
      await _platform.invokeMethod<void>('setMusicMuted', muted);
      if (mounted) setState(() => _muted = muted);
    } on PlatformException {
      if (mounted) setState(() => _muted = null);
    } on MissingPluginException {
      if (mounted) setState(() => _muted = null);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final muted = _muted;
    return IconButton(
      onPressed: muted == null || _saving ? null : _toggle,
      tooltip: switch (muted) {
        null => strings.musicUnavailable,
        true => strings.musicOn,
        false => strings.musicOff,
      },
      icon: Icon(
        muted == false ? Icons.music_note_rounded : Icons.music_off_rounded,
      ),
    );
  }
}
