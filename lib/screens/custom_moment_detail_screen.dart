import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/database/app_database.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'custom_moment_form_screen.dart';
import 'custom_moment_widgets.dart';
import 'moments_form_widgets.dart';
import 'today_screen.dart' show RestPalette, RestType;

final _profileProvider = StreamProvider.autoDispose
    .family<BlockProfile?, String>(
      (ref, id) => ref.watch(momentProfileServiceProvider).watchById(id),
    );

final _iosChosenProvider = FutureProvider.autoDispose.family<bool, String>(
  (ref, id) async =>
      await ref.watch(momentProfileServiceProvider).iosSelectionById(id) !=
      null,
);

/// Vraagt of een eigen moment echt weg mag. Geeft true als de gebruiker
/// bevestigt.
Future<bool> confirmDeleteMoment(BuildContext context, String name) async {
  final l10n = AppLocalizations.of(context);
  final delete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: RestPalette.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(l10n.deleteMomentTitle(name), style: RestType.serif(28)),
      content: Text(l10n.deleteMomentBody, style: RestType.sans(15)),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(
            backgroundColor: RestPalette.danger,
            foregroundColor: RestPalette.background,
            shape: const StadiumBorder(),
            minimumSize: const Size(double.infinity, 54),
          ),
          child: Text(
            l10n.deleteMomentConfirm,
            style: RestType.sans(
              16,
              color: RestPalette.background,
              weight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 4),
        MomentGhostButton(
          label: l10n.keepIt,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    ),
  );
  return delete ?? false;
}

/// Een eigen moment: wat erin zit, aanpassen, verwijderen en starten.
class CustomMomentDetailScreen extends ConsumerWidget {
  const CustomMomentDetailScreen({
    super.key,
    required this.momentId,
    required this.onStart,
    this.isIos,
  });

  final String momentId;
  final ValueChanged<CustomMoment> onStart;

  /// Voor tests; standaard het echte platform.
  final bool? isIos;

  Future<void> _edit(BuildContext context, CustomMoment moment) =>
      Navigator.of(context).push<CustomMoment>(
        MaterialPageRoute<CustomMoment>(
          builder: (_) => CustomMomentFormScreen(moment: moment, isIos: isIos),
        ),
      );

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    CustomMoment moment,
  ) async {
    if (!await confirmDeleteMoment(context, moment.name)) return;
    await ref.read(customMomentRepositoryProvider).softDelete(moment.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final moment = ref
        .watch(customMomentsProvider)
        .value
        ?.where((m) => m.id == momentId)
        .firstOrNull;
    if (moment == null) {
      return const Scaffold(backgroundColor: RestPalette.background);
    }
    final ios = isIos ?? io.Platform.isIOS;
    final String apps;
    if (ios) {
      final chosen =
          ref.watch(_iosChosenProvider(moment.blockProfileId)).value ?? false;
      apps = chosen ? l10n.appsBlockedChosen : l10n.appsBlockedNone;
    } else {
      final count = MomentProfileService.androidAppCount(
        ref.watch(_profileProvider(moment.blockProfileId)).value,
      );
      apps = count == 0 ? l10n.appsBlockedNone : l10n.appsCount(count);
    }
    final duration = localizedDuration(l10n, moment.minutes);

    return Scaffold(
      backgroundColor: RestPalette.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: MomentPrimaryButton(
                label: l10n.startMoment,
                onPressed: () => onStart(moment),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: l10n.back,
                      style: IconButton.styleFrom(
                        backgroundColor: RestPalette.surface,
                        foregroundColor: RestPalette.primary,
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: RestPalette.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        customMomentIconData(moment.icon),
                        size: 34,
                        color: RestPalette.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(moment.name, style: RestType.serif(40)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      MomentPill(label: l10n.customMomentPill, filled: true),
                      MomentPill(label: duration, icon: Icons.schedule),
                    ],
                  ),
                  if (moment.description != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      moment.description!,
                      style: RestType.sans(16, color: RestPalette.accent),
                    ),
                  ],
                  const SizedBox(height: 24),
                  MomentSection(
                    title: l10n.yourSetup,
                    child: Column(
                      children: [
                        _SetupRow(label: l10n.durationLabel, value: duration),
                        const Divider(color: RestPalette.border, height: 20),
                        _SetupRow(label: l10n.appsBlockedLabel, value: apps),
                        const Divider(color: RestPalette.border, height: 20),
                        _SetupRow(
                          label: l10n.momentIconLabel,
                          value: customMomentIconLabel(l10n, moment.icon),
                          icon: customMomentIconData(moment.icon),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: MomentSecondaryButton(
                          label: l10n.editAction,
                          onPressed: () => _edit(context, moment),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MomentSecondaryButton(
                          label: l10n.deleteAction,
                          danger: true,
                          onPressed: () => _delete(context, ref, moment),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: RestType.sans(15, color: RestPalette.accent),
              ),
            ),
            const SizedBox(width: 12),
            if (icon != null) ...[
              ExcludeSemantics(
                child: Icon(icon, size: 18, color: RestPalette.primary),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: RestType.sans(15, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
}
