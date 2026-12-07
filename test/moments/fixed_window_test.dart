import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rest4more/data/moments/fixed_window.dart';
import 'package:rest4more/data/moments/fixed_window_service.dart';
import 'package:rest4more/data/moments/fixed_window_sync.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/repositories/block_profile_repository.dart';
import 'package:rest4more/data/repositories/moment_plan_repository.dart';

import '../data/test_support.dart';

/// Maandag 2 december 2024.
final monday = DateTime(2024, 12, 2);

FixedWindowPlan planWith(Map<int, (int, int)> days, {bool notify = true}) {
  var plan = FixedWindowPlan.initial().copyWith(notify: notify);
  for (final e in days.entries) {
    plan = plan.withDay(WindowDay(
      weekday: e.key,
      enabled: true,
      startMinutes: e.value.$1,
      endMinutes: e.value.$2,
    ));
  }
  return plan;
}

DateTime at(DateTime day, int h, [int m = 0]) =>
    DateTime(day.year, day.month, day.day, h, m);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('schema', () {
    final work = planWith({1: (9 * 60, 16 * 60)});

    test('loopt van begin tot einde, alleen op de eigen dag', () {
      expect(work.activeAt(at(monday, 8, 59)), isNull);
      expect(work.activeAt(at(monday, 9))?.end, at(monday, 16));
      expect(work.activeAt(at(monday, 15, 59)), isNotNull);
      expect(work.activeAt(at(monday, 16)), isNull, reason: 'end is exclusive');
      expect(work.activeAt(at(monday.add(const Duration(days: 1)), 10)), isNull);
    });

    test('een einde voor het begin loopt door tot de dag erna', () {
      // Zondag 22:00 tot maandag 06:00.
      final night = planWith({7: (22 * 60, 6 * 60)});
      final sunday = DateTime(2024, 12, 1);
      final active = night.activeAt(at(monday, 5, 30));
      expect(active?.start, at(sunday, 22));
      expect(active?.end, at(monday, 6));
      expect(night.activeAt(at(monday, 6)), isNull);
      expect(night.day(7).endsNextDay, isTrue);
      expect(night.day(7).lengthMinutes, 8 * 60);
    });

    test('bij overlap wint het laatste einde', () {
      final plan = planWith({1: (22 * 60, 8 * 60), 2: (7 * 60, 12 * 60)});
      final tuesday = DateTime(2024, 12, 3);
      expect(plan.activeAt(at(tuesday, 7, 30))?.end, at(tuesday, 12));
    });

    test('een venster korter dan een kwartier telt niet', () {
      final plan = planWith({1: (9 * 60, 9 * 60 + 10)});
      expect(plan.invalidDays, hasLength(1));
      expect(plan.activeAt(at(monday, 9, 5)), isNull);
      expect(plan.toNative()['days'], isEmpty);
    });

    test('het volgende venster wordt over de week gevonden', () {
      final plan = planWith({3: (13 * 60, 17 * 60)});
      final next = plan.nextAfter(at(monday, 12));
      expect(next?.start, DateTime(2024, 12, 4, 13));
      // Op woensdag na de start: de woensdag erna.
      expect(
        plan.nextAfter(DateTime(2024, 12, 4, 14))?.start,
        DateTime(2024, 12, 11, 13),
      );
    });

    test('de dag erna komt van de kalender, ook bij zomertijd', () {
      // In Europa verspringt de klok in de nacht van 30 op 31 maart 2024.
      final night = planWith({6: (23 * 60, 7 * 60)});
      final o = night.occurrencesBetween(
        DateTime(2024, 3, 30),
        DateTime(2024, 3, 30),
      );
      expect(o.single.end, DateTime(2024, 3, 31, 7));
    });
  });

  group('json', () {
    test('een oud plan met een vaste pauzelengte laadt nog', () {
      final plan = FixedWindowPlan.fromJson({'pause_minutes': 30});
      expect(plan.useTag, isTrue);
    });

    test('heen en terug', () {
      final plan = planWith({1: (540, 960), 7: (1320, 360)}).copyWith(
        blockApps: false,
        notifyLeadMinutes: 10,
        useTag: false,
      );
      final back = FixedWindowPlan.fromJson(plan.toJson());
      expect(back.days, plan.days);
      expect(back.blockApps, isFalse);
      expect(back.notifyLeadMinutes, 10);
      expect(back.useTag, isFalse);
    });

    test('onleesbare waarden vallen terug op de beginwaarde', () {
      final plan = FixedWindowPlan.fromJson({
        'days': [
          {'weekday': 1, 'enabled': 'yes', 'start_minutes': 5000},
          'rubbish',
        ],
        'use_tag': 'no',
        'notify_lead_minutes': -1,
      });
      expect(plan.days, hasLength(7));
      expect(plan.day(1).enabled, isFalse);
      expect(plan.day(1).startMinutes, 9 * 60);
      expect(plan.useTag, isTrue);
      expect(plan.notifyLeadMinutes, 0);
      expect(FixedWindowPlan.fromJson(null).hasEnabledDays, isFalse);
    });

    test('het schema voor het toestel heeft alleen ingeschakelde dagen', () {
      final plan = planWith({2: (540, 960)});
      expect(plan.toNative(), {
        'blockApps': true,
        'useTag': true,
        'days': [
          {'weekday': 2, 'start': 540, 'end': 960},
        ],
      });
    });
  });

  group('startmeldingen', () {
    final text = (
      title: (String s, String e) => 'title',
      body: (String s, String e) => '$s-$e',
    );

    test('één per venster, met de tijd ervoor eraf', () {
      final plan = planWith({1: (540, 960), 3: (600, 660)})
          .copyWith(notifyLeadMinutes: 5);
      final reminders =
          windowStartReminders(plan, text: text, now: at(monday, 8));
      // Acht kalenderdagen: volgende maandag staat er ook al in.
      expect(reminders.map((r) => r.at), [
        at(monday, 8, 55),
        DateTime(2024, 12, 4, 9, 55),
        DateTime(2024, 12, 9, 8, 55),
      ]);
      expect(reminders.first.body, '09:00-16:00');
    });

    test('geen als meldingen uit staan, geen in het verleden', () {
      // Vandaag is al begonnen; alleen volgende week blijft over.
      final plan = planWith({1: (540, 960)});
      expect(
        windowStartReminders(plan.copyWith(notify: false),
            text: text, now: at(monday, 8)),
        isEmpty,
      );
      expect(
        windowStartReminders(plan, text: text, now: at(monday, 10))
            .map((r) => r.at),
        [DateTime(2024, 12, 9, 9)],
      );
    });
  });

  group('stand', () {
    test('leest wat het toestel meldt', () {
      final start = at(monday, 9);
      final end = at(monday, 16);
      final paused = at(monday, 10, 15);
      final status = FixedWindowService.parseStatus({
        'activeStart': start.millisecondsSinceEpoch,
        'activeEnd': end.millisecondsSinceEpoch,
        'pausedUntil': paused.millisecondsSinceEpoch,
        'pauses': [
          at(monday, 10).millisecondsSinceEpoch,
          at(monday, 9, 30).millisecondsSinceEpoch,
          DateTime(2024, 12, 1, 12).millisecondsSinceEpoch,
          'junk',
        ],
      });
      expect(status.active?.start, start);
      expect(status.isPaused(at(monday, 10, 5)), isTrue);
      expect(status.isBlocking(at(monday, 10, 5)), isFalse);
      expect(status.isBlocking(at(monday, 10, 20)), isTrue);
      expect(status.pausesOn(at(monday, 12)), 2);
    });

    test('een pauze zonder lopend venster telt niet als pauze', () {
      final status = FixedWindowService.parseStatus({
        'pausedUntil': at(monday, 10).millisecondsSinceEpoch,
      });
      expect(status.isPaused(at(monday, 9)), isFalse);
      expect(status.isBlocking(at(monday, 9)), isFalse);
    });
  });

  group('toestel', () {
    test('stuurt het schema en de apps van het venster naar Android', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final profiles = MomentProfileService(
        BlockProfileRepository(db),
        IosSelectionStore(db),
      );
      await profiles.saveAndroidPackages(MomentKind.window, {'b.app', 'a.app'});
      await profiles.saveAndroidPackages(MomentKind.tag, {'tag.app'});

      const channel = MethodChannel('test/window');
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() => TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));

      final service = FixedWindowService(profiles,
          channel: channel, isAndroid: true, isIos: false);
      await service.apply(planWith({1: (540, 960)}));

      expect(calls.single.method, 'setWindowSchedule');
      final args = calls.single.arguments as Map;
      expect(args['packages'], ['a.app', 'b.app']);
      expect(args['schedule'], contains('"weekday":1'));
    });

    test('bewaart het plan in moment_plans', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final store = FixedWindowStore(MomentPlanRepository(db));
      expect(await store.load(), isNull);
      final plan = planWith({5: (13 * 60, 17 * 60)}).copyWith(useTag: false);
      await store.save(plan);
      final back = await store.load();
      expect(back?.day(5), plan.day(5));
      expect(back?.useTag, isFalse);
    });
  });
}
