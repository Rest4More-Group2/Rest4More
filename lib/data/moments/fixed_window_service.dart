import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/services.dart';

import '../database/enums.dart' show MomentPlanKind;
import '../repositories/moment_plan_repository.dart';
import 'fixed_window.dart';
import 'moment_blocking.dart';
import 'moment_profiles.dart';

/// Bewaart het plan van het vaste tijdvenster in `moment_plans`, zodat het
/// meegaat met de synchronisatie, net als Avond en Ochtend.
class FixedWindowStore {
  FixedWindowStore(this._repository);

  final MomentPlanRepository _repository;
  static const _version = 1;

  /// Null als er nog niets bewaard is.
  Future<FixedWindowPlan?> load() async {
    final text = await _repository.get(MomentPlanKind.fixedWindow);
    if (text == null) return null;
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map && decoded['version'] == _version) {
        return FixedWindowPlan.fromJson(decoded);
      }
    } on FormatException {
      // Beschadigd: behandel als niet bewaard.
    }
    return null;
  }

  Future<void> save(FixedWindowPlan plan) => _repository.save(
        MomentPlanKind.fixedWindow,
        jsonEncode({'version': _version, ...plan.toJson()}),
      );
}

/// Praat met het toestel over het vaste tijdvenster.
///
/// Het toestel bewaakt het venster zelf, ook als de app dicht is: op Android
/// kijkt de toegankelijkheidsdienst bij elke gebeurtenis naar de klok, op iOS
/// zet een DeviceActivity-extensie de blokkade aan en uit. Een pauze (met de
/// tag of met de knop) en het automatisch weer dichtgaan daarna gebeuren daar
/// ook. Deze klasse geeft het schema en de appkeuze door en leest de stand.
class FixedWindowService {
  FixedWindowService(
    this._profiles, {
    MethodChannel? channel,
    bool? isIos,
    bool? isAndroid,
  })  : _channel = channel ?? blockingChannel,
        _isIos = isIos ?? io.Platform.isIOS,
        _isAndroid = isAndroid ?? io.Platform.isAndroid;

  final MomentProfileService _profiles;
  final MethodChannel _channel;
  final bool _isIos;
  final bool _isAndroid;

  bool get _supported => _isIos || _isAndroid;

  /// Geeft het schema en de appkeuze van het venster aan het toestel. Zonder
  /// ingeschakelde dagen bewaakt het toestel niets meer.
  Future<void> apply(FixedWindowPlan plan) async {
    if (!_supported) return;
    final args = <String, Object?>{'schedule': jsonEncode(plan.toNative())};
    if (_isAndroid) {
      final profile = await _profiles.ensure(MomentKind.window);
      args['packages'] = MomentProfileService.androidPackages(profile).toList();
    } else {
      args['selection'] = await _profiles.iosSelection(MomentKind.window);
    }
    await _channel.invokeMethod<void>('setWindowSchedule', args);
  }

  Future<WindowStatus> status() async {
    if (!_supported) return const WindowStatus();
    final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
      'getWindowState',
    );
    return parseStatus(raw);
  }

  /// Pauzeert het lopende venster [minutes] minuten. Daarna gaan de apps
  /// vanzelf weer dicht.
  Future<void> pause(int minutes) =>
      _channel.invokeMethod<void>('pauseWindow', {'minutes': minutes});

  /// Of de gebruiker net de tag tikte om een pauze te nemen. Het toestel
  /// opent dan de app, die vraagt hoe lang. Wordt één keer teruggegeven.
  Future<bool> takeBreakRequest() async {
    if (!_supported) return false;
    return await _channel.invokeMethod<bool>('takeWindowBreakRequest') ?? false;
  }

  /// Beëindigt een pauze meteen.
  Future<void> resume() => _channel.invokeMethod<void>('resumeWindow');

  /// Stopt het lopende venster tot het einde ervan. Wat iemand zelf aanzet,
  /// mag die ook zelf uitzetten; het volgende venster begint gewoon weer.
  Future<void> stopForNow() => _channel.invokeMethod<void>('stopWindow');

  static DateTime? _time(Object? ms) => ms is int && ms > 0
      ? DateTime.fromMillisecondsSinceEpoch(ms)
      : null;

  /// Zet het antwoord van het toestel om. Tijden komen als milliseconden.
  static WindowStatus parseStatus(Map<Object?, Object?>? raw) {
    if (raw == null) return const WindowStatus();
    final start = _time(raw['activeStart']);
    final end = _time(raw['activeEnd']);
    final pauses = raw['pauses'];
    return WindowStatus(
      active: start != null && end != null
          ? WindowOccurrence(weekday: start.weekday, start: start, end: end)
          : null,
      pausedUntil: _time(raw['pausedUntil']),
      stoppedUntil: _time(raw['stoppedUntil']),
      pauses: [
        if (pauses is List)
          for (final p in pauses) ?_time(p),
      ],
    );
  }
}
