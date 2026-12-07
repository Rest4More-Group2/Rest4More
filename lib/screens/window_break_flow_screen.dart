import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_ios.dart';
import 'package:rest4more/data/moments/fixed_window.dart';
import 'package:rest4more/data/moments/moment_schedule.dart';
import 'package:rest4more/data/moments/unblock_service.dart';
import 'package:rest4more/data/tags/tag_service.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'moments_form_widgets.dart';
import 'today_screen.dart' show RestPalette, RestType;
import 'unblock_flow_screen.dart' show BreathePauseStep;

enum _Step { pause, duration }

/// Een pauze in het vaste tijdvenster, zoals het tijdelijk vrijgeven van een
/// app: eerst even ademen, dan kiezen hoe lang, dan bevestigen. Daarna toont
/// `WindowRunScreen` hoe lang de pauze nog duurt; de apps gaan vanzelf weer
/// dicht.
///
/// Met [fromTag] tikte de gebruiker net de tag: dat was de bewuste handeling,
/// dus de adempauze valt weg. Met [offerTag] kan de gebruiker de tag hier
/// scannen in plaats van te ademen.
///
/// Geeft `true` terug als de pauze is begonnen.
class WindowBreakFlowScreen extends ConsumerStatefulWidget {
  const WindowBreakFlowScreen({
    super.key,
    this.fromTag = false,
    this.offerTag = false,
    this.pause = UnblockPolicy.pause,
    this.now,
  });

  final bool fromTag;
  final bool offerTag;

  /// Hoe lang de adempauze duurt. Alleen tests passen dit aan.
  final Duration pause;
  final DateTime Function()? now;

  @override
  ConsumerState<WindowBreakFlowScreen> createState() =>
      _WindowBreakFlowScreenState();
}

class _WindowBreakFlowScreenState extends ConsumerState<WindowBreakFlowScreen> {
  late _Step _step =
      widget.fromTag || widget.offerTag ? _Step.duration : _Step.pause;

  /// Index in [windowPauseOptions].
  int _choice = windowPauseOptions.indexOf(defaultPauseMinutes);

  /// Gekozen voordat de adempauze kwam (de tag niet gebruikt).
  bool _chosen = false;
  bool _working = false;
  String? _error;

  DateTime get _now => (widget.now ?? DateTime.now)();
  int get _minutes => windowPauseOptions[_choice];

  Future<void> _start() async {
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await ref.read(fixedWindowServiceProvider).pause(_minutes);
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, true);
    } on Object {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).windowActionFailed);
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _scanThenStart() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _working = true);
    final ok = await scanPairedTag(
      context,
      alert: l10n.windowHoldTagToPause,
      onMessage: (m) {
        if (mounted) setState(() => _error = m);
      },
    );
    if (!mounted) return;
    setState(() => _working = false);
    if (ok) await _start();
  }

  /// Zonder tag: eerst de keuze, dan alsnog de adempauze.
  void _withoutTag() => setState(() {
        _chosen = true;
        _step = _Step.pause;
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: RestPalette.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MomentCloseButton(
                      tooltip: AppLocalizations.of(context).endEarlyCloseTooltip,
                    ),
                    Expanded(
                      child: switch (_step) {
                        _Step.pause => BreathePauseStep(
                            duration: widget.pause,
                            onContinue: _chosen
                                ? _start
                                : () => setState(() => _step = _Step.duration),
                          ),
                        _Step.duration => _durationStep(),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _durationStep() {
    final l10n = AppLocalizations.of(context);
    final until = _now.add(Duration(minutes: _minutes));
    final tag = widget.offerTag && !widget.fromTag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(l10n.windowBreakSheetTitle, style: RestType.serif(36)),
        if (widget.fromTag) ...[
          const SizedBox(height: 10),
          Text(
            l10n.windowBreakSheetBodyTag,
            style: RestType.sans(16, color: RestPalette.accent),
          ),
        ],
        const SizedBox(height: 24),
        Expanded(
          child: Row(
            children: [
              // Verticale schuif: omhoog is langer, net als bij vrijgeven.
              SizedBox(
                width: 72,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Semantics(
                    label: l10n.windowBreakLengthLabel,
                    value: l10n.minutesCount(_minutes),
                    child: Slider(
                      value: _choice.toDouble(),
                      min: 0,
                      max: (windowPauseOptions.length - 1).toDouble(),
                      divisions: windowPauseOptions.length - 1,
                      label: l10n.minutesShort(_minutes),
                      activeColor: RestPalette.primary,
                      inactiveColor: RestPalette.surface,
                      onChanged: (v) {
                        if (v.round() != _choice) {
                          HapticFeedback.selectionClick();
                          setState(() => _choice = v.round());
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$_minutes', style: RestType.serif(120)),
                    Text(
                      l10n.minuteUnit(_minutes),
                      style: RestType.sans(20, color: RestPalette.accent),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.appsAvailableUntil(formatTime(until)),
                      style: RestType.sans(16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(_error!,
                style: RestType.sans(14, color: RestPalette.accent)),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: _working ? null : (tag ? _scanThenStart : _start),
          style: FilledButton.styleFrom(
            backgroundColor: RestPalette.gold,
            foregroundColor: RestPalette.ink,
            disabledBackgroundColor: RestPalette.surface,
            elevation: 0,
            shape: const StadiumBorder(),
            minimumSize: const Size(double.infinity, 58),
          ),
          child: Text(
            _working
                ? (tag ? l10n.waitingForTag : l10n.windowStartingBreak)
                : (tag ? l10n.windowBreakScanTag : l10n.windowStartBreak),
            style: RestType.sans(17,
                color: RestPalette.ink, weight: FontWeight.w700),
          ),
        ),
        if (tag) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _working ? null : _withoutTag,
            style: TextButton.styleFrom(
              foregroundColor: RestPalette.primary,
              minimumSize: const Size(double.infinity, 48),
            ),
            child: Text(
              l10n.windowBreakWithoutTag,
              style: RestType.sans(15,
                  color: RestPalette.primary, weight: FontWeight.w600),
            ),
          ),
        ],
      ],
    );
  }
}

/// Scant een gekoppelde tag in de app. Geeft `true` als het een eigen tag
/// was; anders krijgt [onMessage] een tekst voor de gebruiker.
Future<bool> scanPairedTag(
  BuildContext context, {
  required String alert,
  required void Function(String) onMessage,
}) async {
  final l10n = AppLocalizations.of(context);
  Future<void> stop() =>
      NfcManager.instance.stopSession().catchError((_) {});

  final availability = await NfcManager.instance.checkAvailability();
  if (availability != NfcAvailability.enabled) {
    onMessage(availability == NfcAvailability.disabled
        ? l10n.nfcOff
        : l10n.nfcUnsupported);
    return false;
  }
  final done = Completer<bool>();
  // nfc_manager weigert een nieuwe sessie zolang er een oude open staat.
  await stop();
  try {
    await NfcManager.instance.startSession(
      pollingOptions: TagService.pollingOptions,
      alertMessageIos: alert,
      onSessionErrorIos: (error) {
        if (error.code !=
            NfcReaderErrorCodeIos.readerSessionInvalidationErrorUserCanceled) {
          onMessage(l10n.scanningStopped(error.message));
        }
        if (!done.isCompleted) done.complete(false);
      },
      onDiscovered: (tag) async {
        var ok = false;
        try {
          final uuid = TagService.uuidFromTag(tag);
          final known = await TagService.getKnownTags();
          ok = uuid != null && known.contains(uuid);
          if (!ok) onMessage(l10n.notYourTag);
        } on Object {
          onMessage(l10n.couldNotReadTag);
        } finally {
          await stop();
          if (!done.isCompleted) done.complete(ok);
        }
      },
    );
  } on Object {
    await stop();
    onMessage(l10n.couldNotStartScanning);
    return false;
  }
  return done.future;
}
