import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/moments/moment_blocking.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/moments/moment_schedule.dart';
import 'package:rest4more/data/database/converters.dart' show RoutineStepData;
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/progress_providers.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'end_reason_sheet.dart';
import 'nfc_scan_screen.dart';
import 'session_run_screen.dart';
import 'routine_step_progress.dart';
import 'today_screen.dart' show RestPalette, RestType;

/// Starts the routine immediately rather than waiting for its scheduled time.
/// Regular routines use the existing logged session runner and timer.
/// Strict evenings never unlock automatically: a scan is required.
class ManualRoutineScreen extends StatelessWidget {
  const ManualRoutineScreen({
    super.key,
    required this.kind,
    required this.minutes,
    required this.strict,
  });

  final MomentKind kind;
  final int minutes;
  final bool strict;

  @override
  Widget build(BuildContext context) {
    if (strict) return _StrictManualEvening(kind: kind);
    return SessionRunScreen(manualKind: kind, manualMinutes: minutes);
  }
}

class _StrictManualEvening extends ConsumerStatefulWidget {
  const _StrictManualEvening({required this.kind});
  final MomentKind kind;

  @override
  ConsumerState<_StrictManualEvening> createState() =>
      _StrictManualEveningState();
}

class _StrictManualEveningState extends ConsumerState<_StrictManualEvening> {
  bool _busy = true;
  bool _active = false;
  String? _error;
  List<RoutineStepData> _steps = starterEveningSteps;
  DateTime? _startedAt;
  Timer? _stepTicker;

  MomentBlocking get _blocking =>
      MomentBlocking(ref.read(momentProfileServiceProvider));

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_start);
    Future<void>.microtask(_loadSteps);
  }

  @override
  void dispose() {
    _stepTicker?.cancel();
    super.dispose();
  }

  Future<void> _loadSteps() async {
    try {
      final plan = await ref.read(momentPlanStoreProvider).loadEvening();
      if (mounted) {
        setState(() => _steps = plan?.steps ?? starterEveningSteps);
      }
    } catch (error) {
      debugPrint('[routine-steps] Could not load evening steps: $error');
    }
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _blocking.setBlocking(widget.kind, true);
      if (mounted) {
        setState(() {
          _active = true;
          _startedAt = DateTime.now();
        });
        _stepTicker ??= Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted && _active) setState(() {});
        });
      }
      await _logStart();
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).blockStartFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scanToEnd() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const NfcScanScreen(),
        settings: RouteSettings(
          arguments: (isBlocked: true, moment: widget.kind),
        ),
      ),
    );
    if (!mounted) return;
    if (result == false) {
      setState(() => _active = false);
      await _logEnd();
    }
  }

  /// Legt de avond vast voor Progress. De flow zelf verandert niet: lukt
  /// het vastleggen niet, dan merkt de gebruiker daar niets van.
  Future<void> _logStart() async {
    try {
      await ref.read(strictNightLogProvider).begin();
    } on Object {
      // Alleen voor Progress.
    }
  }

  /// Na de kaart: vastleggen, en bij een vroege stop de optionele vraag
  /// waarom. De blokkade is dan al uit.
  Future<void> _logEnd() async {
    try {
      final result = await ref
          .read(strictNightLogProvider)
          .end(mode: widget.kind.name);
      if (result == null || !result.endedEarly || !mounted) return;
      final choice = await showEndReasonSheet(context, afterEnd: true);
      final reason = choice.reason;
      if (reason == null) return;
      await ref
          .read(sessionEndReasonRepositoryProvider)
          .set(result.sessionId, reason);
    } on Object {
      // Alleen voor Progress.
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RestPalette.background,
    appBar: AppBar(
      title: Text(momentKindName(AppLocalizations.of(context), widget.kind)),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context).yourEvening,
              style: RestType.serif(36),
            ),
            const SizedBox(height: 18),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (_error != null) Text(_error!, style: RestType.sans(16)),
            if (_active)
              Text(
                AppLocalizations.of(context).strictEveningActive,
                style: RestType.sans(16),
              ),
            if (_active && _startedAt != null && _steps.isNotEmpty) ...[
              const SizedBox(height: 18),
              RoutineStepProgress(
                steps: _steps,
                elapsed: DateTime.now().difference(_startedAt!),
              ),
            ],
            if (!_busy) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _error != null
                    ? _start
                    : _active
                    ? _scanToEnd
                    : () => Navigator.pop(context),
                child: Text(
                  _error != null
                      ? AppLocalizations.of(context).tryAgain
                      : _active
                      ? AppLocalizations.of(context).scanNfcToEnd
                      : AppLocalizations.of(context).done,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
