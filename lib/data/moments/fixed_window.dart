/// Het vaste tijdvenster: een blok met een begin, een einde en (optioneel)
/// geblokkeerde apps, zonder stappen. Bijvoorbeeld werken van 09:00 tot 16:00,
/// studeren, een middag zonder telefoon of een nachtdienst.
///
/// Geen Flutter en geen database: alleen tijden, zodat de dagwisseling goed te
/// testen is. Het toestel zelf (Android: de toegankelijkheidsdienst, iOS: de
/// DeviceActivity-extensie) rekent hetzelfde uit; zie `FixedWindow.kt` en
/// `FixedWindowShared.swift`. Houd die drie gelijk.
library;

/// Korter mag niet: iOS bewaakt geen blok van minder dan een kwartier.
const int minWindowMinutes = 15;

/// Keuzes voor de lengte van een pauze. De gebruiker kiest bij elke pauze.
const List<int> windowPauseOptions = [5, 15, 30];

/// De lengte die bij een nieuwe pauze vooraf gekozen staat.
const int defaultPauseMinutes = 15;

/// Keuzes voor hoeveel eerder de melding komt. 0 is precies bij de start.
const List<int> windowNotifyLeadOptions = [0, 5, 10, 15, 30];

/// Eén dag in het weekschema. [weekday] is `DateTime.weekday` van de dag
/// waarop het venster begint. Ligt het einde op of voor het begin, dan eindigt
/// het venster de dag erna (bijvoorbeeld een nachtdienst van 22:00 tot 06:00).
class WindowDay {
  const WindowDay({
    required this.weekday,
    this.enabled = false,
    this.startMinutes = 9 * 60,
    this.endMinutes = 16 * 60,
  });

  final int weekday;
  final bool enabled;
  final int startMinutes;
  final int endMinutes;

  bool get endsNextDay => endMinutes <= startMinutes;

  /// Lengte in minuten. Gelijke tijden tellen als een heel etmaal.
  int get lengthMinutes =>
      endsNextDay ? endMinutes + 24 * 60 - startMinutes : endMinutes - startMinutes;

  bool get isValid => lengthMinutes >= minWindowMinutes;

  WindowDay copyWith({bool? enabled, int? startMinutes, int? endMinutes}) =>
      WindowDay(
        weekday: weekday,
        enabled: enabled ?? this.enabled,
        startMinutes: startMinutes ?? this.startMinutes,
        endMinutes: endMinutes ?? this.endMinutes,
      );

  @override
  bool operator ==(Object other) =>
      other is WindowDay &&
      other.weekday == weekday &&
      other.enabled == enabled &&
      other.startMinutes == startMinutes &&
      other.endMinutes == endMinutes;

  @override
  int get hashCode => Object.hash(weekday, enabled, startMinutes, endMinutes);
}

/// Eén keer dat het venster loopt, als echte tijdstippen.
class WindowOccurrence {
  const WindowOccurrence({
    required this.weekday,
    required this.start,
    required this.end,
  });

  /// De dag uit het schema waar dit venster bij hoort.
  final int weekday;
  final DateTime start;
  final DateTime end;

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  @override
  bool operator ==(Object other) =>
      other is WindowOccurrence && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'WindowOccurrence($start – $end)';
}

/// Instellingen van het vaste tijdvenster.
class FixedWindowPlan {
  const FixedWindowPlan({
    required this.days,
    this.blockApps = true,
    this.notify = true,
    this.notifyLeadMinutes = 0,
    this.useTag = true,
  });

  /// Zeven dagen, maandag eerst.
  final List<WindowDay> days;

  /// Of de gekozen apps tijdens het venster dicht gaan. Uit: alleen de
  /// melding en de status, zonder blokkade.
  final bool blockApps;

  /// Of er een melding komt als het venster begint.
  final bool notify;

  /// Hoeveel minuten voor de start de melding komt; 0 is bij de start.
  final int notifyLeadMinutes;

  /// Of de tag de pauzeknop is. Aan: de tag tikken tijdens het venster opent
  /// de keuze voor een pauze, en nog eens tikken beëindigt die. Uit: de tag
  /// doet niets met het venster en pauzeren gaat met de knop in de app.
  final bool useTag;

  /// Standaard werkdagen van 09:00 tot 16:00, maar nog niets aan: de
  /// gebruiker kiest zelf.
  factory FixedWindowPlan.initial() => FixedWindowPlan(
        days: [for (var d = 1; d <= 7; d++) WindowDay(weekday: d)],
      );

  bool get hasEnabledDays => days.any((d) => d.enabled);

  /// De ingeschakelde dagen die te kort zijn.
  List<WindowDay> get invalidDays =>
      [for (final d in days) if (d.enabled && !d.isValid) d];

  WindowDay day(int weekday) => days.firstWhere((d) => d.weekday == weekday);

  FixedWindowPlan copyWith({
    List<WindowDay>? days,
    bool? blockApps,
    bool? notify,
    int? notifyLeadMinutes,
    bool? useTag,
  }) =>
      FixedWindowPlan(
        days: days ?? this.days,
        blockApps: blockApps ?? this.blockApps,
        notify: notify ?? this.notify,
        notifyLeadMinutes: notifyLeadMinutes ?? this.notifyLeadMinutes,
        useTag: useTag ?? this.useTag,
      );

  FixedWindowPlan withDay(WindowDay day) => copyWith(days: [
        for (final d in days) d.weekday == day.weekday ? day : d,
      ]);

  /// Het venster dat loopt op [now], of null. Een venster van gisteren dat
  /// na middernacht doorloopt telt ook mee. Overlappen twee vensters, dan
  /// geldt het venster dat het laatst eindigt.
  WindowOccurrence? activeAt(DateTime now) {
    WindowOccurrence? best;
    for (final o in occurrencesBetween(
      DateTime(now.year, now.month, now.day - 1),
      DateTime(now.year, now.month, now.day + 1),
    )) {
      if (o.contains(now) && (best == null || o.end.isAfter(best.end))) {
        best = o;
      }
    }
    return best;
  }

  /// Het eerstvolgende venster dat na [now] begint, binnen een week.
  WindowOccurrence? nextAfter(DateTime now) {
    for (final o in occurrencesBetween(
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day + 8),
    )) {
      if (o.start.isAfter(now)) return o;
    }
    return null;
  }

  /// Alle vensters die beginnen op een kalenderdag van [from] tot en met
  /// [to], op volgorde. Alleen jaar, maand en dag tellen mee.
  ///
  /// De dag erna komt van de kalender, niet van `+ 24 uur`, zodat het ook
  /// klopt als de klok die nacht verspringt.
  List<WindowOccurrence> occurrencesBetween(DateTime from, DateTime to) {
    final result = <WindowOccurrence>[];
    final last = DateTime(to.year, to.month, to.day);
    for (var date = DateTime(from.year, from.month, from.day);
        !date.isAfter(last);
        date = DateTime(date.year, date.month, date.day + 1)) {
      final day = this.day(date.weekday);
      if (!day.enabled || !day.isValid) continue;
      final start = DateTime(
        date.year,
        date.month,
        date.day,
        day.startMinutes ~/ 60,
        day.startMinutes % 60,
      );
      final end = DateTime(
        date.year,
        date.month,
        date.day + (day.endsNextDay ? 1 : 0),
        day.endMinutes ~/ 60,
        day.endMinutes % 60,
      );
      result.add(WindowOccurrence(weekday: date.weekday, start: start, end: end));
    }
    return result;
  }

  Map<String, Object?> toJson() => {
        'days': [
          for (final d in days)
            {
              'weekday': d.weekday,
              'enabled': d.enabled,
              'start_minutes': d.startMinutes,
              'end_minutes': d.endMinutes,
            },
        ],
        'block_apps': blockApps,
        'notify': notify,
        'notify_lead_minutes': notifyLeadMinutes,
        'use_tag': useTag,
      };

  /// Wat het toestel nodig heeft om het venster zelf te bewaken, ook als de
  /// app dicht is. Alleen de ingeschakelde, geldige dagen.
  Map<String, Object?> toNative() => {
        'blockApps': blockApps,
        'useTag': useTag,
        'days': [
          for (final d in days)
            if (d.enabled && d.isValid)
              {
                'weekday': d.weekday,
                'start': d.startMinutes,
                'end': d.endMinutes,
              },
        ],
      };

  /// Leest een bewaard plan. Onleesbare of ontbrekende delen krijgen de
  /// beginwaarde, zodat een oud of beschadigd plan nooit de pagina breekt.
  static FixedWindowPlan fromJson(Object? json) {
    final initial = FixedWindowPlan.initial();
    if (json is! Map) return initial;
    final byDay = <int, Map>{};
    final rawDays = json['days'];
    if (rawDays is List) {
      for (final item in rawDays) {
        if (item is Map && item['weekday'] is int) {
          byDay[item['weekday'] as int] = item;
        }
      }
    }
    final fallback = initial.days.first;
    return FixedWindowPlan(
      days: [
        for (var d = 1; d <= 7; d++)
          WindowDay(
            weekday: d,
            enabled: byDay[d]?['enabled'] == true,
            startMinutes:
                _minutes(byDay[d]?['start_minutes'], fallback.startMinutes),
            endMinutes: _minutes(byDay[d]?['end_minutes'], fallback.endMinutes),
          ),
      ],
      blockApps: json['block_apps'] is bool
          ? json['block_apps'] as bool
          : initial.blockApps,
      notify: json['notify'] is bool ? json['notify'] as bool : initial.notify,
      notifyLeadMinutes: windowNotifyLeadOptions
              .contains(json['notify_lead_minutes'])
          ? json['notify_lead_minutes'] as int
          : initial.notifyLeadMinutes,
      useTag: json['use_tag'] is bool ? json['use_tag'] as bool : initial.useTag,
    );
  }
}

int _minutes(Object? value, int fallback) =>
    value is int && value >= 0 && value < 1440 ? value : fallback;

/// Hoe het venster er nu voor staat, zoals het toestel het bijhoudt.
class WindowStatus {
  const WindowStatus({
    this.active,
    this.pausedUntil,
    this.stoppedUntil,
    this.pauses = const [],
  });

  /// Het venster dat nu loopt, of null.
  final WindowOccurrence? active;

  /// Tot wanneer de pauze loopt, als er een loopt.
  final DateTime? pausedUntil;

  /// Als de gebruiker het venster voor vandaag heeft gestopt: tot het einde.
  final DateTime? stoppedUntil;

  /// Wanneer de gebruiker een pauze nam (met tag of knop).
  final List<DateTime> pauses;

  bool isPaused(DateTime now) =>
      active != null && pausedUntil != null && pausedUntil!.isAfter(now);

  bool isStopped(DateTime now) =>
      active != null && stoppedUntil != null && stoppedUntil!.isAfter(now);

  /// Of de apps nu echt dicht zijn (als het plan blokkeren aan heeft).
  bool isBlocking(DateTime now) =>
      active != null && !isPaused(now) && !isStopped(now);

  /// Aantal pauzes op de kalenderdag van [now]. Een eerlijke, positieve maat:
  /// elke pauze is een bewuste keuze.
  int pausesOn(DateTime now) => pauses
      .where((p) =>
          p.year == now.year && p.month == now.month && p.day == now.day)
      .length;
}
