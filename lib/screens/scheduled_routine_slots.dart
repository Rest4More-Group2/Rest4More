import 'package:flutter/material.dart';
import 'package:rest4more/data/database/converters.dart' show RoutineStepData;
import 'package:rest4more/data/moments/moment_schedule.dart';

import 'today_screen.dart' show RestPalette, RestType;

/// Visual, read-only schedule for both Morning and Evening routines.
/// Uses the existing step durations and schedule calculations; it does not
/// change reminders, NFC behavior, saved plans or when blocking starts/ends.
class ScheduledRoutineSlots extends StatelessWidget {
  const ScheduledRoutineSlots({
    super.key,
    required this.start,
    required this.steps,
  });

  final DateTime start;
  final List<RoutineStepData> steps;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return Text('No activities scheduled yet.', style: RestType.sans(14));
    }

    // The final timestamp is the end of the last activity.
    final times = stepClock(start, steps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Semantics(
            label: '${formatTime(times[i])} to ${formatTime(times[i + 1])}, '
                '${steps[i].title}, ${formatDuration(stepMinutes(steps[i]))}',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: RestPalette.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RestPalette.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 5,
                    height: 48,
                    decoration: BoxDecoration(
                      color: RestPalette.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${formatTime(times[i])} – ${formatTime(times[i + 1])}',
                          style: RestType.sans(
                            15,
                            color: RestPalette.primary,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          steps[i].title,
                          style: RestType.sans(15, weight: FontWeight.w600),
                        ),
                        Text(
                          formatDuration(stepMinutes(steps[i])),
                          style: RestType.sans(12, color: RestPalette.accent),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.schedule_outlined,
                      color: RestPalette.accent, size: 20),
                ],
              ),
            ),
          ),
          if (i != steps.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
