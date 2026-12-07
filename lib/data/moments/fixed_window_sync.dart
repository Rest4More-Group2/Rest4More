import '../notifications/reminder_scheduler.dart';
import 'fixed_window.dart';
import 'fixed_window_service.dart';

/// Teksten voor de startmelding, uit de vertalingen.
typedef WindowStartText = ({
  String Function(String start, String end) title,
  String Function(String start, String end) body,
});

/// Brengt het toestel in lijn met het bewaarde plan: het schema en de apps
/// naar het toestel, en de startmeldingen voor de komende week opnieuw.
///
/// Wordt aangeroepen na opslaan en telkens als de app weer naar voren komt,
/// zodat er altijd een week aan meldingen klaarstaat.
Future<void> syncFixedWindow({
  required FixedWindowPlan plan,
  required FixedWindowService service,
  required ReminderScheduler scheduler,
  required WindowStartText text,
  DateTime? now,
}) async {
  await service.apply(plan);
  await scheduler.scheduleWindowStarts(
    windowStartReminders(plan, text: text, now: now ?? DateTime.now()),
  );
}

/// De startmeldingen voor de komende acht dagen. Leeg als meldingen uit staan.
List<WindowStartReminder> windowStartReminders(
  FixedWindowPlan plan, {
  required WindowStartText text,
  required DateTime now,
}) {
  if (!plan.notify) return const [];
  final reminders = <WindowStartReminder>[];
  for (final o in plan.occurrencesBetween(
    now,
    DateTime(now.year, now.month, now.day + 7),
  )) {
    final at = o.start.subtract(Duration(minutes: plan.notifyLeadMinutes));
    if (!at.isAfter(now)) continue;
    final start = _hhmm(o.start);
    final end = _hhmm(o.end);
    reminders.add(WindowStartReminder(
      at: at,
      title: text.title(start, end),
      body: text.body(start, end),
    ));
  }
  return reminders;
}

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
