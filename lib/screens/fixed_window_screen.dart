import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/moments/fixed_window.dart';
import 'package:rest4more/data/moments/fixed_window_sync.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/moments/moment_schedule.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/notification_providers.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'moment_apps_section.dart';
import 'moments_form_widgets.dart';
import 'today_screen.dart' show RestPalette, RestType;

/// De teksten van de startmelding, voor [syncFixedWindow].
WindowStartText windowStartText(AppLocalizations l10n, FixedWindowPlan plan) => (
      title: (start, end) => l10n.windowNotifyTitle,
      body: (start, end) => !plan.blockApps
          ? l10n.windowNotifyBody(start, end)
          : plan.useTag
              ? l10n.windowNotifyBodyBlocking(start, end)
              : l10n.windowNotifyBodyBlockingNoTag(start, end),
    );

/// Brengt het toestel in lijn met het bewaarde plan, als er een is. Voor de
/// app-schil: zo staat er altijd een week aan startmeldingen klaar.
Future<void> resyncFixedWindow(WidgetRef ref, AppLocalizations l10n) async {
  final plan = await ref.read(fixedWindowStoreProvider).load();
  if (plan == null) return;
  await syncFixedWindow(
    plan: plan,
    service: ref.read(fixedWindowServiceProvider),
    scheduler: ref.read(reminderSchedulerProvider),
    text: windowStartText(l10n, plan),
  );
}

/// Waarde in de keuze voor de melding: geen melding.
const int _notifyOff = -1;

/// Pagina van het vaste tijdvenster, zoals die van de avond: per dag een begin
/// en een einde, de apps, een melding en of de tag de pauzeknop is. Het
/// toestel start en stopt het venster zelf; zolang het loopt, staan de tijd en
/// de pauze op `WindowRunScreen`.
class FixedWindowScreen extends StatefulWidget {
  const FixedWindowScreen({
    super.key,
    this.initial,
    this.onSave,
    this.onOpenRunning,
    this.hasTags = true,
    this.now,
  });

  final FixedWindowPlan? initial;
  final ValueChanged<FixedWindowPlan>? onSave;

  /// Alleen als er nu een venster loopt: naar het scherm van dat venster.
  final VoidCallback? onOpenRunning;

  /// Of er een gekoppelde tag is; zonder zegt de tag-sectie hoe je er een
  /// koppelt.
  final bool hasTags;

  /// Voor tests: de "nu" waarmee het voorbeeld wordt uitgerekend.
  final DateTime? now;

  @override
  State<FixedWindowScreen> createState() => _FixedWindowScreenState();
}

class _FixedWindowScreenState extends State<FixedWindowScreen> {
  late FixedWindowPlan _plan = widget.initial ?? FixedWindowPlan.initial();

  void _setDay(WindowDay day) => setState(() => _plan = _plan.withDay(day));

  void _setAllTimes({int? start, int? end}) => setState(() {
        _plan = _plan.copyWith(
          days: [
            for (final day in _plan.days)
              day.copyWith(startMinutes: start, endMinutes: end),
          ],
        );
      });

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (_plan.invalidDays.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.windowTooShort(minWindowMinutes))),
      );
      return;
    }
    widget.onSave?.call(_plan);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = widget.now ?? DateTime.now();
    final preview = _plan.nextAfter(now) ?? _plan.activeAt(now);
    return MomentPage(
      title: l10n.momentWindowTitle,
      subtitle: l10n.windowSubtitle,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MomentPrimaryButton(
            label: l10n.saveWindow,
            onPressed: widget.onSave == null ? null : _save,
          ),
          if (widget.onOpenRunning != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: widget.onOpenRunning,
              child: Text(l10n.windowOpenRunning),
            ),
          ],
        ],
      ),
      children: [
        MomentSection(
          title: l10n.windowBlockTitle,
          note: _plan.blockApps ? null : l10n.windowBlockOffNote,
          child: _switchRow(
            label: l10n.windowBlockLabel,
            value: _plan.blockApps,
            onChanged: (v) =>
                setState(() => _plan = _plan.copyWith(blockApps: v)),
          ),
        ),
        if (_plan.blockApps) const MomentAppsSection(kind: MomentKind.window),
        MomentSection(
          title: l10n.windowDaysTitle,
          note: l10n.windowDaysNote,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Text(l10n.setTimeForAllDays)),
                  TimeButton(
                    minutes: _plan.days.first.startMinutes,
                    onChanged: (m) => _setAllTimes(start: m),
                  ),
                  _dash(),
                  TimeButton(
                    minutes: _plan.days.first.endMinutes,
                    onChanged: (m) => _setAllTimes(end: m),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final day in _plan.days) _dayRow(l10n, day),
            ],
          ),
        ),
        MomentSection(
          title: l10n.reminders,
          note: l10n.remindersNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(l10n.windowNotifyLabel),
              ChoiceChips<int>(
                options: const [_notifyOff, ...windowNotifyLeadOptions],
                selected: _plan.notify ? _plan.notifyLeadMinutes : _notifyOff,
                onSelected: (v) => setState(
                  () => _plan = v == _notifyOff
                      ? _plan.copyWith(notify: false)
                      : _plan.copyWith(notify: true, notifyLeadMinutes: v),
                ),
                labelOf: (v) => v == _notifyOff
                    ? l10n.off
                    : v == 0
                        ? l10n.windowNotifyAtStart
                        : l10n.minutesShort(v),
              ),
            ],
          ),
        ),
        MomentSection(
          title: l10n.windowUseTagTitle,
          note: !widget.hasTags
              ? l10n.windowUseTagNoTags
              : _plan.useTag
                  ? l10n.windowUseTagNote
                  : l10n.windowUseTagOffNote,
          child: _switchRow(
            label: l10n.windowUseTagLabel,
            value: _plan.useTag,
            onChanged: (v) => setState(() => _plan = _plan.copyWith(useTag: v)),
          ),
        ),
        if (_plan.useTag)
          MomentSection(
            title: l10n.windowTagTipTitle,
            child: Text(l10n.windowTagTipBody, style: RestType.sans(15)),
          ),
        if (preview != null)
          MomentSection(
            title: l10n.yourWeekdayWindow(
              localizedWeekday(context, preview.start.weekday),
            ),
            child: _timeline(l10n, preview),
          ),
      ],
    );
  }

  Widget _timeline(AppLocalizations l10n, WindowOccurrence o) => Column(
        children: [
          if (_plan.notify)
            TimelineRow(
              time: formatTime(
                o.start.subtract(Duration(minutes: _plan.notifyLeadMinutes)),
              ),
              title: l10n.headsUp,
              detail: l10n.windowHeadsUpDetail,
            ),
          TimelineRow(
            time: formatTime(o.start),
            title: l10n.windowStarts,
            detail: _plan.blockApps ? l10n.blockingStartsHere : null,
          ),
          TimelineRow(
            time: formatTime(o.end),
            title: _plan.blockApps ? l10n.windowEndsBlockingEnds : l10n.windowEnds,
            detail: o.end.day != o.start.day ? l10n.windowEndsNextDay : null,
            last: true,
          ),
        ],
      );

  Widget _dash() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text('–', style: RestType.sans(15, color: RestPalette.accent)),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: RestType.sans(14, weight: FontWeight.w600)),
      );

  Widget _switchRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      MergeSemantics(
        child: Row(
          children: [
            Expanded(child: Text(label, style: RestType.sans(15))),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: RestPalette.background,
              activeTrackColor: RestPalette.primary,
            ),
          ],
        ),
      );

  /// Zoals [WeekdayTimeRow], maar met een begin en een einde.
  Widget _dayRow(AppLocalizations l10n, WindowDay day) {
    final hint = !day.enabled
        ? null
        : !day.isValid
            ? l10n.windowTooShort(minWindowMinutes)
            : day.endsNextDay
                ? l10n.windowEndsNextDay
                : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Switch(
            value: day.enabled,
            onChanged: (v) => _setDay(day.copyWith(enabled: v)),
            activeThumbColor: RestPalette.background,
            activeTrackColor: RestPalette.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedWeekday(context, day.weekday),
                  style: RestType.sans(
                    15,
                    weight: FontWeight.w600,
                    color: day.enabled ? RestPalette.ink : RestPalette.accent,
                  ),
                ),
                if (hint != null)
                  Text(hint,
                      style: RestType.sans(12, color: RestPalette.accent)),
              ],
            ),
          ),
          Semantics(
            label: l10n.windowStartLabel,
            child: TimeButton(
              minutes: day.startMinutes,
              enabled: day.enabled,
              onChanged: (m) => _setDay(day.copyWith(startMinutes: m)),
            ),
          ),
          _dash(),
          Semantics(
            label: l10n.windowEndLabel,
            child: TimeButton(
              minutes: day.endMinutes,
              enabled: day.enabled,
              onChanged: (m) => _setDay(day.copyWith(endMinutes: m)),
            ),
          ),
        ],
      ),
    );
  }
}
