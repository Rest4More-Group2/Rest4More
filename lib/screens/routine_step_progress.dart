import 'package:flutter/material.dart';
import 'package:rest4more/data/database/converters.dart' show RoutineStepData;
import 'package:rest4more/data/moments/moment_schedule.dart'
    show formatClock, stepMinutes;

import 'today_screen.dart' show RestPalette, RestType;

/// The active step is derived from elapsed session time, not a separate timer.
/// This way the app keeps its existing app-blocking session and pause behavior.
class RoutineStepProgress extends StatelessWidget {
  const RoutineStepProgress({
    super.key,
    required this.steps,
    required this.elapsed,
  });

  final List<RoutineStepData> steps;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    final dutch = Localizations.localeOf(context).languageCode == 'nl';
    var secondsIntoRoutine = elapsed.inSeconds < 0 ? 0 : elapsed.inSeconds;
    var currentIndex = 0;

    while (currentIndex < steps.length) {
      final stepSeconds = stepMinutes(steps[currentIndex]) * 60;
      if (secondsIntoRoutine < stepSeconds) break;
      secondsIntoRoutine -= stepSeconds;
      currentIndex++;
    }

    final completed = currentIndex >= steps.length;
    final current = completed ? steps.last : steps[currentIndex];
    final stepSeconds = stepMinutes(current) * 60;
    final timeLeft = completed
        ? Duration.zero
        : Duration(seconds: stepSeconds - secondsIntoRoutine);
    final progress = completed
        ? 1.0
        : (secondsIntoRoutine / stepSeconds).clamp(0.0, 1.0).toDouble();
    final nextTitle = !completed && currentIndex + 1 < steps.length
        ? steps[currentIndex + 1].title
        : null;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey<int>(currentIndex),
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: RestPalette.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: RestPalette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              completed
                  ? (dutch ? 'ROUTINE VOLTOOID' : 'ROUTINE COMPLETE')
                  : (dutch
                      ? 'STAP ${currentIndex + 1} VAN ${steps.length}'
                      : 'STEP ${currentIndex + 1} OF ${steps.length}'),
              textAlign: TextAlign.center,
              style: RestType.sans(
                12,
                color: RestPalette.accent,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              completed
                  ? (dutch ? 'Alle stappen afgerond' : 'All steps completed')
                  : current.title,
              textAlign: TextAlign.center,
              style: RestType.serif(32),
            ),
            const SizedBox(height: 14),
            Text(
              formatClock(timeLeft),
              textAlign: TextAlign.center,
              style: RestType.serif(48),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: RestPalette.border,
                color: RestPalette.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              completed
                  ? (dutch
                      ? 'Je routine is klaar.'
                      : 'Your routine is finished.')
                  : nextTitle == null
                      ? (dutch ? 'Laatste stap' : 'Final step')
                      : (dutch ? 'Hierna: $nextTitle' : 'Next: $nextTitle'),
              textAlign: TextAlign.center,
              style: RestType.sans(14, color: RestPalette.accent),
            ),
          ],
        ),
      ),
    );
  }
}
