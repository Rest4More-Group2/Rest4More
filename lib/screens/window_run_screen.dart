import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/moments/fixed_window.dart';
import 'package:rest4more/data/moments/fixed_window_service.dart';
import 'package:rest4more/data/moments/moment_schedule.dart';
import 'package:rest4more/data/tags/tag_service.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'end_early_screen.dart';
import 'moment_timer_display.dart';
import 'moments_form_widgets.dart';
import 'moments_widgets.dart';
import 'today_screen.dart' show RestPalette, RestType;
import 'unblocked_screen.dart' show StatusChip;
import 'window_break_flow_screen.dart';

/// Klok voor lange tijden: `5:12:09`, of `12:09` onder het uur. Een venster
/// duurt vaak uren; `formatClock` zou dan `312:09` tonen.
String formatLongClock(Duration d) {
  final s = d.isNegative ? Duration.zero : d;
  final h = s.inHours;
  if (h == 0) return formatClock(s);
  final m = (s.inMinutes % 60).toString().padLeft(2, '0');
  final sec = (s.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$sec';
}

/// Het scherm van een lopend vast tijdvenster, in de vorm van de lopende
/// sessie: hoeveel tijd er nog is, wanneer het eindigt, hoeveel pauzes
/// vandaag, en één knop voor een pauze. Tijdens een pauze lijkt het op
/// `UnblockedScreen`: de apps zijn beschikbaar tot een vaste tijd.
///
/// De app opent hier vanzelf als ze naar voren komt tijdens een venster (zie
/// `UnblockRequestListener`). Wie het scherm sluit, ziet het dat venster niet
/// meer vanzelf; het volgende venster wel. Het venster zelf loopt door: het
/// toestel bewaakt het, niet dit scherm.
class WindowRunScreen extends ConsumerStatefulWidget {
  const WindowRunScreen({super.key, this.breakFromTag = false});

  /// De gebruiker tikte net de tag: vraag meteen hoe lang de pauze duurt.
  final bool breakFromTag;

  /// Of het scherm nu open is, zodat het niet twee keer opent.
  static bool get isOpen => _openCount > 0;
  static int _openCount = 0;

  @override
  ConsumerState<WindowRunScreen> createState() => _WindowRunScreenState();
}

class _WindowRunScreenState extends ConsumerState<WindowRunScreen>
    with WidgetsBindingObserver {
  FixedWindowPlan? _plan;
  WindowStatus _status = const WindowStatus();
  bool _loaded = false;
  int _tagCount = 0;
  bool _busy = false;
  String? _error;
  Timer? _clock;
  Timer? _poll;
  StreamSubscription<void>? _windowChanges;

  FixedWindowService get _service => ref.read(fixedWindowServiceProvider);

  @override
  void initState() {
    super.initState();
    WindowRunScreen._openCount++;
    WidgetsBinding.instance.addObserver(this);
    _windowChanges = TagService.windowChanges.listen((_) => _checkTag());
    // De klok tikt elke seconde; de stand van het toestel elke 15 seconden.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => _refresh());
    _load();
  }

  @override
  void dispose() {
    WindowRunScreen._openCount--;
    WidgetsBinding.instance.removeObserver(this);
    _windowChanges?.cancel();
    _clock?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkTag();
  }

  Future<void> _load() async {
    final plan = await ref.read(fixedWindowStoreProvider).load();
    final tags =
        await TagService.getKnownTags().catchError((_) => <String>[]);
    if (!mounted) return;
    setState(() {
      _plan = plan ?? FixedWindowPlan.initial();
      _tagCount = tags.length;
    });
    await _refresh();
    if (!mounted) return;
    setState(() => _loaded = true);
    if (widget.breakFromTag && _status.isBlocking(DateTime.now())) {
      await _takeBreak(fromTag: true);
    }
  }

  Future<void> _refresh() async {
    try {
      final status = await _service.status();
      if (mounted) setState(() => _status = status);
    } on Object catch (e) {
      debugPrint('Window status error: $e');
    }
  }

  /// Een tik op de tag terwijl dit scherm open is: vraag hoe lang de pauze
  /// duurt. (Een tik die een pauze beëindigt, laat alleen de stand bijwerken.)
  Future<void> _checkTag() async {
    final requested =
        await _service.takeBreakRequest().catchError((_) => false);
    await _refresh();
    if (requested && mounted && _status.isBlocking(DateTime.now())) {
      await _takeBreak(fromTag: true);
    }
  }

  /// Elke seconde de klok bij. Loopt een pauze of het venster net af, dan
  /// meteen de stand van het toestel ophalen.
  void _tick() {
    if (!mounted) return;
    final now = DateTime.now();
    final active = _status.active;
    final pausedUntil = _status.pausedUntil;
    if ((active != null && !now.isBefore(active.end)) ||
        (pausedUntil != null &&
            !now.isBefore(pausedUntil) &&
            now.difference(pausedUntil) < const Duration(seconds: 2))) {
      _refresh();
    }
    setState(() {});
  }

  bool get _tagOn => (_plan?.useTag ?? false) && _tagCount > 0;

  /// Een pauze, via dezelfde stappen als het tijdelijk vrijgeven van een app.
  Future<void> _takeBreak({bool fromTag = false}) async {
    if (_busy) return;
    _busy = true;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => WindowBreakFlowScreen(
          fromTag: fromTag,
          offerTag: !fromTag && _tagOn,
        ),
      ),
    );
    _busy = false;
    await _refresh();
  }

  /// Eerder stoppen, met dezelfde adempauze als een sessie eerder stoppen.
  Future<void> _askToStop() async {
    if (_busy) return;
    _busy = true;
    final l10n = AppLocalizations.of(context);
    final stop = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EndEarlyScreen(
          readyBody: l10n.windowStopReadyBody,
          endLabel: l10n.windowStopConfirm,
          footnote: l10n.windowStopBody,
        ),
      ),
    );
    _busy = false;
    if (stop == true) await _act(_service.stopForNow);
  }

  Future<void> _act(Future<void> Function() action) async {
    setState(() => _error = null);
    try {
      await action();
    } on Object catch (e) {
      debugPrint('Window action error: $e');
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).windowActionFailed);
      }
    }
    await _refresh();
  }

  /// Een pauze eerder beëindigen met de tag, als de gebruiker dat zo wil.
  Future<void> _scanToEndBreak() async {
    if (_busy) return;
    _busy = true;
    final l10n = AppLocalizations.of(context);
    final ok = await scanPairedTag(
      context,
      alert: l10n.windowHoldTagToResume,
      onMessage: (m) {
        if (mounted) setState(() => _error = m);
      },
    );
    _busy = false;
    if (ok) await _act(_service.resume);
  }

  // ---------------------------------------------------------------------------
  // Opbouw

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final paused = _loaded && _status.isPaused(now);
    return Scaffold(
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: l10n.back,
                      style: IconButton.styleFrom(
                        backgroundColor: RestPalette.surface,
                        foregroundColor: RestPalette.primary,
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (paused)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: StatusChip(
                        label: _soon(now)
                            ? l10n.unblockedLockingSoonChip
                            : l10n.unblockedAvailableChip,
                        dot: _soon(now) ? RestPalette.accent : RestPalette.gold,
                      ),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: RestPalette.surface,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const RestMomentIcon(
                            index: 5, color: RestPalette.primary, size: 30),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      paused
                          ? (_soon(now)
                              ? l10n.unblockedAlmostTime
                              : l10n.windowOnBreak)
                          : l10n.momentWindowTitle,
                      style: RestType.serif(44),
                    ),
                  ),
                  const Spacer(),
                  if (!_loaded)
                    const Center(
                      child:
                          CircularProgressIndicator(color: RestPalette.primary),
                    )
                  else
                    ..._body(l10n, now),
                  const Spacer(),
                  if (_error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: RestType.sans(14, color: RestPalette.accent),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_loaded) ..._actions(l10n, now),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Minder dan een minuut pauze over, zoals op `UnblockedScreen`.
  bool _soon(DateTime now) {
    final until = _status.pausedUntil;
    return until != null && until.difference(now) < const Duration(minutes: 1);
  }

  Widget _note(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: RestType.sans(16, color: RestPalette.accent),
      );

  Widget? _pausesLine(AppLocalizations l10n, DateTime now) {
    final pauses = _status.pausesOn(now);
    if (pauses == 0) return null;
    return Text(
      l10n.windowPausesToday(pauses),
      textAlign: TextAlign.center,
      style: RestType.sans(14, color: RestPalette.accent),
    );
  }

  List<Widget> _body(AppLocalizations l10n, DateTime now) {
    final plan = _plan!;
    final active = _status.active;
    final pauses = _pausesLine(l10n, now);

    if (active == null) {
      final next = plan.nextAfter(now);
      return [
        Text(l10n.wellDone,
            textAlign: TextAlign.center, style: RestType.serif(40)),
        const SizedBox(height: 12),
        _note(next == null
            ? l10n.windowNoNext
            : l10n.windowNext(
                localizedWeekday(context, next.start.weekday),
                formatTime(next.start),
                formatTime(next.end),
              )),
        if (pauses != null) ...[const SizedBox(height: 12), pauses],
      ];
    }

    final range = l10n.windowRangeLine(
        '${formatTime(active.start)} – ${formatTime(active.end)}');

    if (_status.isPaused(now)) {
      final until = _status.pausedUntil!;
      final started = _status.pauses.isEmpty
          ? now
          : _status.pauses.reduce((a, b) => a.isAfter(b) ? a : b);
      final length = until.difference(started);
      final left = until.difference(now);
      return [
        MomentTimerDisplay(
          clockText: formatClock(left.isNegative ? Duration.zero : left),
          semanticLabel: _soon(now)
              ? l10n.unblockedLockSoonSemantics
              : l10n.unblockedLockAgainIn(
                  localizedDuration(l10n, minutesLeft(left))),
          progress: length.inSeconds <= 0
              ? 1
              : 1 - left.inSeconds / length.inSeconds,
          barColor: RestPalette.gold,
        ),
        const SizedBox(height: 20),
        _note(_soon(now)
            ? l10n.unblockedLockSoonNote
            : plan.blockApps
                ? l10n.unblockedAppsLockAgainAt(formatTime(until))
                : l10n.windowStatusPaused(formatTime(until))),
        const SizedBox(height: 6),
        Text(range,
            textAlign: TextAlign.center,
            style: RestType.sans(14, color: RestPalette.accent)),
        if (pauses != null) ...[const SizedBox(height: 6), pauses],
      ];
    }

    final stopped = _status.isStopped(now);
    final total = active.end.difference(active.start);
    final left = active.end.difference(now);
    return [
      MomentTimerDisplay(
        clockText: formatLongClock(left),
        semanticLabel: l10n.timeLeft(localizedDuration(l10n, minutesLeft(left))),
        progress:
            total.inSeconds <= 0 ? 1 : 1 - left.inSeconds / total.inSeconds,
        barColor: stopped ? RestPalette.border : RestPalette.primary,
      ),
      const SizedBox(height: 20),
      _note(stopped
          ? l10n.windowStoppedBody(formatTime(active.end))
          : plan.blockApps
              ? l10n.appsSetAsideUntil(formatTime(active.end))
              : l10n.windowStatusRunning(formatTime(active.end))),
      const SizedBox(height: 6),
      Text(range,
          textAlign: TextAlign.center,
          style: RestType.sans(14, color: RestPalette.accent)),
      if (pauses != null) ...[const SizedBox(height: 6), pauses],
    ];
  }

  List<Widget> _actions(AppLocalizations l10n, DateTime now) {
    final active = _status.active;
    if (active == null) {
      return [
        MomentPrimaryButton(
          label: l10n.done,
          onPressed: () => Navigator.maybePop(context),
        ),
      ];
    }
    if (_status.isPaused(now)) {
      return [
        if (_tagOn) ...[
          TextButton(
            onPressed: _scanToEndBreak,
            style: TextButton.styleFrom(
              foregroundColor: RestPalette.primary,
              minimumSize: const Size(double.infinity, 48),
            ),
            child: Text(l10n.windowScanToResume,
                style: RestType.sans(15,
                    color: RestPalette.primary, weight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
        ],
        MomentPrimaryButton(
          label: l10n.unblockedBlockAgain,
          onPressed: () => _act(_service.resume),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.unblockedBlockNote,
          textAlign: TextAlign.center,
          style: RestType.sans(13, color: RestPalette.accent),
        ),
      ];
    }
    if (_status.isStopped(now)) {
      return [
        MomentPrimaryButton(
          label: l10n.windowStartAgain,
          onPressed: () => _act(_service.resume),
        ),
      ];
    }
    return [
      if (_tagOn) ...[
        Text(l10n.windowOrTapTag,
            textAlign: TextAlign.center,
            style: RestType.sans(14, color: RestPalette.accent)),
        const SizedBox(height: 12),
      ],
      MomentPrimaryButton(label: l10n.windowTakeBreak, onPressed: _takeBreak),
      const SizedBox(height: 8),
      // Zelfde vorm als "End early" op het sessiescherm.
      OutlinedButton(
        onPressed: _askToStop,
        style: OutlinedButton.styleFrom(
          foregroundColor: RestPalette.primary,
          side: const BorderSide(color: RestPalette.border),
          shape: const StadiumBorder(),
          minimumSize: const Size(double.infinity, 58),
        ),
        child: Text(
          l10n.endEarly,
          style: RestType.sans(17,
              color: RestPalette.primary, weight: FontWeight.w600),
        ),
      ),
    ];
  }
}
