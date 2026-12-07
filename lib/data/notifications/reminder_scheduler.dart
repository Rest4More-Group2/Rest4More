import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'daily_reminder_plan.dart';

enum EveningReminderKind { headsUp, followUp }

/// Identifies the evening and the scheduled start when a reminder is tapped.
class EveningReminderTap {
  const EveningReminderTap({
    required this.eveningDate,
    required this.startsAt,
    required this.kind,
  });

  /// The calendar day the evening belongs to, including for late bedtimes.
  final DateTime eveningDate;
  final DateTime startsAt;
  final EveningReminderKind kind;

  static const prefix = 'evening-routine:';

  String get payload {
    final date = DateTime.utc(
      eveningDate.year,
      eveningDate.month,
      eveningDate.day,
    );

    return '$prefix${date.millisecondsSinceEpoch}:'
        '${startsAt.millisecondsSinceEpoch}:${kind.name}';
  }

  static EveningReminderTap? parse(String? payload) {
    if (payload == null || !payload.startsWith(prefix)) return null;

    final parts = payload.substring(prefix.length).split(':');
    if (parts.length != 3) return null;

    final dayMillis = int.tryParse(parts[0]);
    final startMillis = int.tryParse(parts[1]);
    final kind = switch (parts[2]) {
      'headsUp' => EveningReminderKind.headsUp,
      'followUp' => EveningReminderKind.followUp,
      _ => null,
    };

    if (dayMillis == null || startMillis == null || kind == null) {
      return null;
    }

    try {
      final day = DateTime.fromMillisecondsSinceEpoch(dayMillis, isUtc: true);
      return EveningReminderTap(
        eveningDate: DateTime(day.year, day.month, day.day),
        startsAt: DateTime.fromMillisecondsSinceEpoch(startMillis),
        kind: kind,
      );
    } on ArgumentError {
      return null;
    }
  }
}

abstract class ReminderScheduler {
  Stream<int> get taps;
  Stream<String> get sessionEndTaps;
  Stream<EveningReminderTap> get eveningReminderTaps;

  Stream<int> get morningReminderTaps;
  Future<int?> launchedFromMorningReminder();

  Future<void> setMorningReminder({
  required int weekday,
  required int? wakeMinutes,
  required String title,
  required String body,
  });

  Future<void> replaceAll(List<DailyReminder> reminders);
  Future<void> cancelDailyReminders();
  Future<void> cancelAll();

  Future<int?> launchedFrom();
  Future<String?> launchedFromSessionEnd();
  Future<EveningReminderTap?> launchedFromEveningReminder();

  Future<void> scheduleSessionEnd({
    required String sessionId,
    required String title,
    required String body,
    required DateTime endsAt,
  });

  Future<void> cancelSessionEnd();

  /// Replaces the reminders for one evening. Pass null for followUpAt
  /// when the user selects Off.
  Future<void> scheduleEveningReminders({
    required DateTime eveningDate,
    required DateTime startsAt,
    required DateTime headsUpAt,
    required DateTime? followUpAt,
    required String headsUpTitle,
    required String headsUpBody,
    required String followUpTitle,
    required String followUpBody,
  });

  Future<void> cancelEveningReminders(DateTime eveningDate);

  /// Replaces every start notification of the fixed time window. Times in
  /// the past are skipped.
  Future<void> scheduleWindowStarts(List<WindowStartReminder> reminders);
}

/// One start notification for the fixed time window.
class WindowStartReminder {
  const WindowStartReminder({
    required this.at,
    required this.title,
    required this.body,
  });

  final DateTime at;
  final String title;
  final String body;
}

class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _sessionEndNotificationId = 900000001;
  static const _dailyTimerNotificationId = 900000002;

  // Two IDs per evening: one for the heads-up and one for the follow-up.
  static const _eveningIdBase = 1000000000;
  static const _eveningIdLimit = 1100000000;

  // The fixed time window: one ID per upcoming start, a week or so ahead.
  static const _windowIdBase = 1200000000;
  static const _windowIdLimit = 1200000100;
  static const _windowPayload = 'fixed-window';

  static const _sessionPayloadPrefix = 'session-end:';
  static const _dailyTimerPayloadPrefix = 'daily-timer:';

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<int>.broadcast();
  final _sessionEndTaps = StreamController<String>.broadcast();
  final _eveningReminderTaps = StreamController<EveningReminderTap>.broadcast();

  static const _morningIdBase = 1100000000;
static const _morningPrefix = 'morning-routine:';

final _morningTaps = StreamController<int>.broadcast();

@override
Stream<int> get morningReminderTaps => _morningTaps.stream;

int? _morningWeekday(String? payload) {
  if (payload == null || !payload.startsWith(_morningPrefix)) return null;
  final day = int.tryParse(payload.substring(_morningPrefix.length));
  return day != null && day >= 1 && day <= 7 ? day : null;
}

@override
Future<int?> launchedFromMorningReminder() async {
  final response = await _launchResponse();
  return _morningWeekday(response?.payload);
}

@override
Future<void> setMorningReminder({
  required int weekday,
  required int? wakeMinutes,
  required String title,
  required String body,
}) async {
  await _init();
  final id = _morningIdBase + weekday;

  if (wakeMinutes == null) {
    await _plugin.cancel(id: id);
    return;
  }

  await _useDeviceTimeZone();
  final now = tz.TZDateTime.now(tz.local);
  final daysAhead = (weekday - now.weekday) % 7;

  tz.TZDateTime occurrence(int offset) => tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day + offset,
    wakeMinutes ~/ 60,
    wakeMinutes % 60,
  );

  final first = occurrence(daysAhead);
  await _plugin.zonedSchedule(
    id: id,
    scheduledDate: first.isAfter(now) ? first : occurrence(daysAhead + 7),
    matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    androidScheduleMode: await _scheduleMode(),
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'morning_routine_reminders',
        'Morning routine reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentBanner: true,
        presentList: true,
        presentSound: true,
      ),
    ),
    title: title,
    body: body,
    payload: '$_morningPrefix$weekday',
  );
}

  Future<void>? _ready;

  static const _dailyReminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_step',
      'Daily step reminder',
      channelDescription: 'A gentle reminder for your daily step.',
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _sessionEndDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'quiet_session_end',
      'Quiet session finished',
      channelDescription: 'A quiet reminder when a timed session ends.',
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: false,
      presentBanner: false,
      presentList: true,
      presentSound: false,
      presentBadge: false,
      interruptionLevel: InterruptionLevel.passive,
    ),
  );

  static const _eveningReminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'evening_routine_reminders',
      'Evening routine reminders',
      channelDescription: 'Heads-up and follow-up for your evening routine.',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      presentBadge: false,
      interruptionLevel: InterruptionLevel.active,
    ),
  );

  @override
  Stream<int> get taps => _taps.stream;

  @override
  Stream<String> get sessionEndTaps => _sessionEndTaps.stream;

  @override
  Stream<EveningReminderTap> get eveningReminderTaps =>
      _eveningReminderTaps.stream;

  Future<void> _init() => _ready ??= () async {
    tz_data.initializeTimeZones();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is requested separately, when the user chooses it.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
         // New: handle a morning notification tap.
        if (payload != null && payload.startsWith(_morningPrefix)) {
          final weekday = _morningWeekday(payload);
          if (weekday != null) _morningTaps.add(weekday);
            return;
          }

        if (payload != null && payload.startsWith(EveningReminderTap.prefix)) {
          final tap = EveningReminderTap.parse(payload);
          if (tap != null) _eveningReminderTaps.add(tap);
          return;
        }

        // Opening the app is enough: the window itself already runs.
        if (payload == _windowPayload) return;

        if (payload != null && payload.startsWith(_sessionPayloadPrefix)) {
          _sessionEndTaps.add(payload.substring(_sessionPayloadPrefix.length));
          return;
        }

        final id = response.id;
        if (id != null) _taps.add(id);
      },
    );
  }();

  Future<void> _useDeviceTimeZone() async {
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object catch (e) {
      // tz.local stays UTC here. Reminder times don't depend on it: they are
      // built from the OS-local DateTime (see replaceAll).
      debugPrint('Could not read device time zone: $e');
    }
  }

  @override
  Future<void> replaceAll(List<DailyReminder> reminders) async {
    await _init();
    await _useDeviceTimeZone();
    await cancelDailyReminders();

    final mode = await _scheduleMode();
    final now = tz.TZDateTime.now(tz.local);

    for (final reminder in reminders) {
      // Build the moment with the OS time zone (DST-aware), not tz.local,
      // which is UTC when the zone lookup fails.
      final at = tz.TZDateTime.from(
        DateTime(
          reminder.date.year,
          reminder.date.month,
          reminder.date.day,
          reminder.minutes ~/ 60,
          reminder.minutes % 60,
        ),
        tz.local,
      );

      if (!at.isAfter(now)) continue;

      await _plugin.zonedSchedule(
        id: reminder.id,
        scheduledDate: at,
        notificationDetails: _dailyReminderDetails,
        androidScheduleMode: mode,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.programmeDayId,
      );
    }
  }

  @override
  Future<void> scheduleSessionEnd({
    required String sessionId,
    required String title,
    required String body,
    required DateTime endsAt,
  }) async {
    await _init();
    await _useDeviceTimeZone();
    await _plugin.cancel(id: _sessionEndNotificationId);

    if (!endsAt.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id: _sessionEndNotificationId,
      scheduledDate: tz.TZDateTime.from(endsAt, tz.local),
      notificationDetails: _sessionEndDetails,
      androidScheduleMode: await _scheduleMode(),
      title: title,
      body: body,
      payload: '$_sessionPayloadPrefix$sessionId',
    );
  }

  @override
  Future<void> cancelSessionEnd() async {
    await _init();
    await _plugin.cancel(id: _sessionEndNotificationId);
  }

  int _eveningId(DateTime eveningDate, EveningReminderKind kind) {
    // UTC calendar dates keep the ID stable across daylight-saving changes.
    final day = DateTime.utc(
      eveningDate.year,
      eveningDate.month,
      eveningDate.day,
    ).difference(DateTime.utc(2000)).inDays;

    return _eveningIdBase + day * 2 + kind.index;
  }

  @override
  Future<void> scheduleEveningReminders({
    required DateTime eveningDate,
    required DateTime startsAt,
    required DateTime headsUpAt,
    required DateTime? followUpAt,
    required String headsUpTitle,
    required String headsUpBody,
    required String followUpTitle,
    required String followUpBody,
  }) async {
    await _init();
    await _useDeviceTimeZone();

    final mode = await _scheduleMode();

    Future<void> replaceReminder({
      required EveningReminderKind kind,
      required DateTime? at,
      required String title,
      required String body,
    }) async {
      final id = _eveningId(eveningDate, kind);

      // This also clears an old follow-up when the user switches it off.
      if (at == null || !at.isAfter(DateTime.now())) {
        await _plugin.cancel(id: id);
        return;
      }

      final tap = EveningReminderTap(
        eveningDate: eveningDate,
        startsAt: startsAt,
        kind: kind,
      );

      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: _eveningReminderDetails,
        androidScheduleMode: mode,
        title: title,
        body: body,
        payload: tap.payload,
      );
    }

    await replaceReminder(
      kind: EveningReminderKind.headsUp,
      at: headsUpAt,
      title: headsUpTitle,
      body: headsUpBody,
    );

    await replaceReminder(
      kind: EveningReminderKind.followUp,
      at: followUpAt,
      title: followUpTitle,
      body: followUpBody,
    );
  }

  @override
  Future<void> cancelEveningReminders(DateTime eveningDate) async {
    await _init();
    for (final kind in EveningReminderKind.values) {
      await _plugin.cancel(id: _eveningId(eveningDate, kind));
    }
  }

  static const _windowDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'fixed_window',
      'Fixed time window',
      channelDescription: 'Tells you when your fixed time window begins.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  @override
  Future<void> scheduleWindowStarts(List<WindowStartReminder> reminders) async {
    await _init();
    await _useDeviceTimeZone();

    for (var id = _windowIdBase; id < _windowIdLimit; id++) {
      await _plugin.cancel(id: id);
    }

    final mode = await _scheduleMode();
    final now = DateTime.now();
    var id = _windowIdBase;
    for (final reminder in reminders) {
      if (id >= _windowIdLimit) break;
      if (!reminder.at.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: id++,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
        notificationDetails: _windowDetails,
        androidScheduleMode: mode,
        title: reminder.title,
        body: reminder.body,
        payload: _windowPayload,
      );
    }
  }

  Future<AndroidScheduleMode> _scheduleMode() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android == null) return AndroidScheduleMode.exactAllowWhileIdle;

    final exact = await android.canScheduleExactNotifications() ?? false;
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  bool _isNonDailyNotification(int id, String? payload) {
    return id == _sessionEndNotificationId ||
        id == _dailyTimerNotificationId ||
        (id >= _eveningIdBase && id < _eveningIdLimit) ||
        (id >= _windowIdBase && id < _windowIdLimit) ||
        (id > _morningIdBase && id <= _morningIdBase + 7) ||
        payload == _windowPayload ||
        (payload?.startsWith(_sessionPayloadPrefix) ?? false) ||
        (payload?.startsWith(_dailyTimerPayloadPrefix) ?? false) ||
        (payload?.startsWith(EveningReminderTap.prefix) ?? false);
  }

  @override
  Future<void> cancelDailyReminders() async {
    await _init();

    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (!_isNonDailyNotification(request.id, request.payload)) {
        await _plugin.cancel(id: request.id);
      }
    }

    // Active notifications may only expose an ID, so the reserved evening
    // ID range also protects reminders already in the notification center.
    try {
      final active = await _plugin.getActiveNotifications();
      for (final notification in active) {
        final id = notification.id;
        if (id != null && !_isNonDailyNotification(id, null)) {
          await _plugin.cancel(id: id);
        }
      }
    } on Object {
      // Some platforms only support querying pending notifications.
    }
  }

  @override
  Future<void> cancelAll() async {
    await _init();
    await _plugin.cancelAll();
  }

  Future<NotificationResponse?> _launchResponse() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();

    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse;
  }

  @override
  Future<int?> launchedFrom() async {
    final response = await _launchResponse();
    final id = response?.id;
    if (id == null || _isNonDailyNotification(id, response?.payload)) {
      return null;
    }
    return id;
  }

  @override
  Future<String?> launchedFromSessionEnd() async {
    final response = await _launchResponse();
    final payload = response?.payload;

    if (payload == null || !payload.startsWith(_sessionPayloadPrefix)) {
      return null;
    }
    return payload.substring(_sessionPayloadPrefix.length);
  }

  @override
  Future<EveningReminderTap?> launchedFromEveningReminder() async {
    final response = await _launchResponse();
    return EveningReminderTap.parse(response?.payload);
  }
}
