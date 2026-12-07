import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/moments/session_runner.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/providers/notification_providers.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'package:rest4more/data/notifications/reminder_scheduler.dart';
import 'evening_reminder_screen.dart';
import 'fixed_window_screen.dart' show resyncFixedWindow;

import 'moments_screen.dart';
import 'moments_widgets.dart';
import 'profile_tab.dart';
import 'session_run_screen.dart';
import 'progress_tab.dart';
import 'today_screen.dart' show RestPalette, RestType;
import 'today_tab.dart';

import 'saved_moment_pages.dart';

/// The app after onboarding. Daily reminder taps open Today; a session-end
/// notification tap returns to the still-active Focus or Reading session.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, this.onStartStep, this.onStartFocus});

  final ValueChanged<int>? onStartStep;
  final VoidCallback? onStartFocus;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  static const _todayTab = 0;
  static const _momentsTab = 1;

  int _selectedTab = _todayTab;
  StreamSubscription<int>? _taps;
  StreamSubscription<String>? _sessionEndTaps;
  String? _openingSessionId;
  StreamSubscription<EveningReminderTap>? _eveningReminderTaps;
  String? _openingEvening;
  StreamSubscription<int>? _morningReminderTaps;
  int? _openingMorning;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final reminders = ref.read(reminderServiceProvider);
    reminders.sync();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resyncWindow());

    final scheduler = ref.read(reminderSchedulerProvider);

    // Existing daily reminder handling.
    _taps = scheduler.taps.listen(_openedFromReminder);
    scheduler.launchedFrom().then((id) {
      if (id != null) _openedFromReminder(id);
    }, onError: (Object _) {});

    // Session-end notification handling.
    _sessionEndTaps =
        scheduler.sessionEndTaps.listen(_openSessionEnd);
    scheduler.launchedFromSessionEnd().then((sessionId) {
      if (sessionId != null) _openSessionEnd(sessionId);
    }, onError: (Object _) {});

    // Evening reminder notification handling.
    _eveningReminderTaps =
        scheduler.eveningReminderTaps.listen(_openEveningReminder);
    scheduler.launchedFromEveningReminder().then((tap) {
      if (tap != null) _openEveningReminder(tap);
    }, onError: (Object _) {});
    
    _morningReminderTaps =
    scheduler.morningReminderTaps.listen(_openMorningReminder);

     scheduler.launchedFromMorningReminder().then((weekday) {
      if (weekday != null) _openMorningReminder(weekday);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _taps?.cancel();
    _sessionEndTaps?.cancel();
    _eveningReminderTaps?.cancel();
    _morningReminderTaps?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    final reminders = ref.read(reminderServiceProvider);
    reminders.reconcileWithPermission().whenComplete(reminders.sync);
    _resyncWindow();
  }

  /// Houdt de startmeldingen van het vaste tijdvenster een week vooruit en
  /// het schema op het toestel gelijk aan het bewaarde plan.
  void _resyncWindow() {
    if (!mounted) return;
    resyncFixedWindow(ref, AppLocalizations.of(context)).catchError(
      (Object e) => debugPrint('Could not sync fixed window: $e'),
    );
  }

  /// A daily reminder opens Today, including when another screen is on top.
  void _openedFromReminder(int id) {
    ref.read(reminderServiceProvider).markOpened(id);
    if (!mounted) return;

    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _selectedTab = _todayTab);
  }

  /// Opens the session named by the notification, if that session is still
  /// active. This ignores stale notifications from sessions already ended.
  Future<void> _openSessionEnd(String sessionId) async {
    if (_openingSessionId == sessionId) return;
    _openingSessionId = sessionId;

    try {
      final RunningSession? session =
          await ref.read(sessionRunnerProvider).current();

      if (!mounted || session == null || session.id != sessionId) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
      setState(() => _selectedTab = _momentsTab);

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => SessionRunScreen(resume: session),
        ),
      );
    } finally {
      if (_openingSessionId == sessionId) {
        _openingSessionId = null;
      }
    }
  }

  Future<void> _openEveningReminder(EveningReminderTap tap) async {
    if (!mounted) return;

    final key = '${tap.eveningDate.millisecondsSinceEpoch}:'
        '${tap.startsAt.millisecondsSinceEpoch}';
    if (_openingEvening == key) return;
    _openingEvening = key;

    try {
      final plan = await ref.read(momentPlanStoreProvider).loadEvening();
      if (!mounted || _openingEvening != key || plan == null) return;

      final enabled = plan.days.any(
        (day) => day.weekday == tap.eveningDate.weekday && day.enabled,
      );
      if (!enabled || plan.steps.isEmpty) return;

      final navigator = Navigator.of(context);
      navigator.popUntil((route) => route.isFirst);
      setState(() => _selectedTab = _momentsTab);

      await navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => EveningReminderScreen(tap: tap, plan: plan),
        ),
      );
    } catch (error) {
      debugPrint('[evening-reminder] Could not open reminder: $error');
    } finally {
      if (_openingEvening == key) {
        _openingEvening = null;
      }
    }
  }

  Future<void> _openMorningReminder(int weekday) async {
  if (!mounted || _openingMorning == weekday) return;
  _openingMorning = weekday;

  try {
    final plan = await ref.read(momentPlanStoreProvider).loadMorning();
    if (!mounted || _openingMorning != weekday || plan == null) return;

    final enabled = plan.days.any(
      (day) => day.weekday == weekday && day.enabled,
    );
    if (!enabled || plan.steps.isEmpty) return;

    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    setState(() => _selectedTab = _momentsTab);

    await navigator.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const SavedMorningScreen(fromReminder: true),
      ),
    );
  } catch (error) {
    debugPrint('[morning-reminder] Could not open reminder: $error');
  } finally {
    if (_openingMorning == weekday) {
      _openingMorning = null;
    }
  }
}

  void _selectTab(int index) {
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
    backgroundColor: RestPalette.background,
    body: IndexedStack(
      index: _selectedTab,
      children: [
        TodayTab(onStartStep: widget.onStartStep),
        MomentsScreen(onStartFocus: widget.onStartFocus),
        const ProgressTab(),
        const ProfileTab(),
      ],
    ),
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        color: RestPalette.surface,
        border: Border(top: BorderSide(color: RestPalette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
          child: Row(
            children: List.generate(4, (index) {
              final labels = [
                l10n.tabToday,
                l10n.tabMoments,
                l10n.tabProgress,
                l10n.tabProfile,
              ];
              final selected = index == _selectedTab;
              final color = selected ? RestPalette.primary : RestPalette.accent;
              return Expanded(
                child: Semantics(
                  selected: selected,
                  child: TextButton(
                    onPressed: () => _selectTab(index),
                    style: TextButton.styleFrom(
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 2,
                      ),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeInOut,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? RestPalette.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: selected ? 1.1 : 1,
                            duration: const Duration(milliseconds: 220),
                            child: RestMomentIcon(
                              index: index,
                              color: color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            labels[index],
                            style: RestType.sans(
                              11,
                              color: color,
                              weight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    ),
  );
  }
}