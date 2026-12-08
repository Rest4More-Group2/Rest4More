
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:rest4more/data/moments/moment_plans.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/moments/moment_schedule.dart';

import 'moment_apps_section.dart';
import 'moments_form_widgets.dart';
import 'routine_steps_editor.dart';
import 'scheduled_routine_slots.dart';
import 'today_screen.dart' show RestType;

/// Avondpagina: je kiest wanneer je naar bed gaat en wat je avond bevat,
/// de app telt terug.
class EveningScreen extends StatefulWidget {
  const EveningScreen({
    super.key,
    this.initial,
    this.onSave,
    this.onStartNow,
    this.now,
  });

  final EveningPlan? initial;
  final ValueChanged<EveningPlan>? onSave;
  final Future<void> Function(EveningPlan)? onStartNow;

  /// Voor tests: de "nu" waarmee het voorbeeld wordt uitgerekend.
  final DateTime? now;

  @override
  State<EveningScreen> createState() => _EveningScreenState();
}

class _EveningScreenState extends State<EveningScreen> {
  late EveningPlan _plan = widget.initial ?? EveningPlan.initial();
  bool _starting = false;

  Future<void> _startNow() async {
    if (_starting || widget.onStartNow == null) return;

    setState(() => _starting = true);

    try {
      await widget.onStartNow!(_plan);
    } finally {
      if (mounted) {
        setState(() => _starting = false);
      }
    }
  }

  void _setDay(EveningDay day) => setState(() {
    _plan = _plan.copyWith(
      days: [
        for (final d in _plan.days)
          d.weekday == day.weekday ? day : d,
      ],
    );
  });

  void _setAllTimes(int minutes) => setState(() {
    _plan = _plan.copyWith(
      days: [
        for (final day in _plan.days)
          day.copyWith(bedtimeMinutes: minutes),
      ],
    );
  });

  /// De eerstvolgende ingeschakelde avond, voor het voorbeeld.
  ({EveningDay day, EveningTimes times})? _preview() {
    final now = widget.now ?? DateTime.now();
    final total = totalMinutes(_plan.steps);

    for (var i = 0; i < 7; i++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day + i,
      );

      final day = _plan.days.firstWhere(
        (d) => d.weekday == date.weekday,
      );

      if (!day.enabled) continue;

      return (
        day: day,
        times: eveningTimes(
          eveningDate: date,
          bedtimeMinutes: day.bedtimeMinutes,
          windDownLeadMinutes: _plan.windDownLeadMinutes,
          blockLeadMinutes: total,
          graceMinutes: _plan.secondReminderMinutes,
        ),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview();
    final strict = _plan.end == EveningEnd.atNextScan;
    final steps = _plan.steps;
    final l10n = AppLocalizations.of(context);

    return MomentPage(
      title: l10n.momentEveningTitle,
      subtitle: l10n.eveningSubtitle,

      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MomentPrimaryButton(
            label: _starting
                ? l10n.startingRoutine
                : l10n.startEveningNow,
            onPressed:
                _starting ||
                    widget.onStartNow == null ||
                    steps.isEmpty
                ? null
                : _startNow,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed:
                _starting ||
                    widget.onSave == null ||
                    steps.isEmpty
                ? null
                : () => widget.onSave!(_plan),
            child: Text(l10n.saveEvening),
          ),
        ],
      ),

      children: [
        const MomentAppsSection(kind: MomentKind.evening),

        // Bedtime settings
        MomentSection(
          title: l10n.bedtimePerDay,
          note: l10n.bedtimeNote,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.setTimeForAllDays),
                  ),
                  TimeButton(
                    minutes: _plan.days.first.bedtimeMinutes,
                    onChanged: _setAllTimes,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final day in _plan.days)
                WeekdayTimeRow(
                  name: localizedWeekday(
                    context,
                    day.weekday,
                  ),
                  enabled: day.enabled,
                  minutes: day.bedtimeMinutes,
                  hint: day.bedtimeAfterMidnight
                      ? l10n.eveningAfterMidnight
                      : null,
                  onEnabled: (v) =>
                      _setDay(day.copyWith(enabled: v)),
                  onMinutes: (m) => _setDay(
                    day.copyWith(bedtimeMinutes: m),
                  ),
                ),
            ],
          ),
        ),

        // Routine activities
        MomentSection(
          title: l10n.yourEvening,
          note: l10n.yourEveningNote,
          child: RoutineStepsEditor(
            steps: steps,
            library: eveningStepLibrary,
            onChanged: (s) => setState(
              () => _plan = _plan.copyWith(steps: s),
            ),
          ),
        ),

        // Reminder settings
        MomentSection(
          title: l10n.reminders,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(l10n.headsUpBefore),
              ChoiceChips<int>(
                options: const [15, 30, 45, 60],
                selected: _plan.windDownLeadMinutes,
                onSelected: (v) => setState(
                  () => _plan = _plan.copyWith(
                    windDownLeadMinutes: v,
                  ),
                ),
                labelOf: (v) => l10n.minutesShort(v),
              ),
              const SizedBox(height: 16),
              _label(l10n.secondReminder),
              ChoiceChips<int>(
                options: const [0, 5, 10, 15, 30],
                selected: _plan.secondReminderMinutes,
                onSelected: (v) => setState(
                  () => _plan = _plan.copyWith(
                    secondReminderMinutes: v,
                  ),
                ),
                labelOf: (v) => v == 0
                    ? l10n.off
                    : l10n.afterMinutes(v),
              ),
            ],
          ),
          note: l10n.remindersNote,
        ),

        // Blocking end settings
        MomentSection(
          title: l10n.whenBlockingEnds,
          child: ChoiceChips<EveningEnd>(
            options: EveningEnd.values,
            selected: _plan.end,
            onSelected: (v) => setState(
              () => _plan = _plan.copyWith(end: v),
            ),
            labelOf: (v) => eveningEndLabel(l10n, v),
          ),
          note: strict
              ? l10n.strictOvernight
              : l10n.liftsAtBedtime,
        ),

        // Sprint 6: Scheduled time slots for each activity
        if (preview != null && steps.isNotEmpty)
          MomentSection(
            title: l10n.yourWeekdayEvening(
              localizedWeekday(
                context,
                preview.day.weekday,
              ),
            ),
            child: _scheduledTimeline(
              preview.times,
              strict,
            ),
          ),
      ],
    );
  }

  /// Sprint 6:
  /// Display routine activities in separate scheduled time slots,
  /// while preserving the original reminder and bedtime information.
  Widget _scheduledTimeline(
    EveningTimes times,
    bool strict,
  ) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Existing wind-down reminder
        TimelineRow(
          time: formatTime(times.windDown),
          title: l10n.headsUp,
          detail: l10n.headsUpDetail,
        ),

        const SizedBox(height: 12),

        // New scheduled routine activity cards
        ScheduledRoutineSlots(
          start: times.blockStart,
          steps: _plan.steps,
        ),

        const SizedBox(height: 12),

        // Existing bedtime and blocking information
        TimelineRow(
          time: formatTime(times.bedtime),
          title: strict
              ? l10n.bedtime
              : l10n.bedtimeBlockingEnds,
          detail: strict
              ? l10n.blockingStaysUntilScan
              : null,
          last: true,
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: RestType.sans(
        14,
        weight: FontWeight.w600,
      ),
    ),
  );
}
