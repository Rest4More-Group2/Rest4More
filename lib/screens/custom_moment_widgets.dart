import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/database/app_database.dart';
import 'package:rest4more/data/moments/custom_moments.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/moments/session_runner.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'today_screen.dart' show RestPalette, RestType;

IconData customMomentIconData(CustomMomentIcon icon) => switch (icon) {
      CustomMomentIcon.sprout => Icons.spa_outlined,
      CustomMomentIcon.book => Icons.menu_book_outlined,
      CustomMomentIcon.moon => Icons.bedtime_outlined,
      CustomMomentIcon.sun => Icons.wb_sunny_outlined,
      CustomMomentIcon.headphones => Icons.headphones_outlined,
      CustomMomentIcon.wind => Icons.air,
    };

String customMomentIconLabel(AppLocalizations l10n, CustomMomentIcon icon) =>
    switch (icon) {
      CustomMomentIcon.sprout => l10n.momentIconSprout,
      CustomMomentIcon.book => l10n.momentIconBook,
      CustomMomentIcon.moon => l10n.momentIconMoon,
      CustomMomentIcon.sun => l10n.momentIconSun,
      CustomMomentIcon.headphones => l10n.momentIconHeadphones,
      CustomMomentIcon.wind => l10n.momentIconWind,
    };

/// Kleine ronde label, zoals "My moment" (gevuld) of "1 h 15 min".
class MomentPill extends StatelessWidget {
  const MomentPill({
    super.key,
    required this.label,
    this.filled = false,
    this.icon,
  });

  final String label;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = filled ? RestPalette.background : RestPalette.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? RestPalette.primary : RestPalette.background,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: filled ? RestPalette.primary : RestPalette.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: RestType.sans(13, color: color, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Een gestippelde rand met ronde hoeken, voor de kaart "Create your own
/// moment".
class DashedOutline extends StatelessWidget {
  const DashedOutline({super.key, required this.child, this.radius = 22});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashedPainter(radius),
        child: child,
      );
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = RestPalette.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.7),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter old) => old.radius != radius;
}

/// Het eigen moment dat bij dit blokkeerprofiel hoort, als het nog bestaat.
/// Buiten `build` met [listen] false.
CustomMoment? customMomentForProfile(
  WidgetRef ref,
  String? profileId, {
  bool listen = true,
}) {
  if (profileId == null) return null;
  final all = listen
      ? ref.watch(customMomentsProvider)
      : ref.read(customMomentsProvider);
  return all.value
      ?.where((m) => m.blockProfileId == profileId)
      .firstOrNull;
}

/// De naam van het moment van een lopende sessie: bij een eigen moment de
/// naam die de gebruiker koos. Buiten `build` met [listen] false.
String sessionMomentName(
  WidgetRef ref,
  AppLocalizations l10n,
  RunningSession session, {
  bool listen = true,
}) {
  if (session.kind == MomentKind.custom) {
    final custom = customMomentForProfile(
      ref,
      session.blockProfileId,
      listen: listen,
    );
    if (custom != null) return custom.name;
  }
  return momentKindName(l10n, session.kind);
}

/// De zes iconen om uit te kiezen, als ronde knoppen.
class CustomMomentIconPicker extends StatelessWidget {
  const CustomMomentIconPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CustomMomentIcon selected;
  final ValueChanged<CustomMomentIcon> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 8,
      children: [
        for (final icon in CustomMomentIcon.values)
          Semantics(
            button: true,
            selected: icon == selected,
            label: customMomentIconLabel(l10n, icon),
            excludeSemantics: true,
            child: Material(
              color: icon == selected
                  ? RestPalette.primary
                  : RestPalette.background,
              shape: CircleBorder(
                side: BorderSide(
                  color: icon == selected
                      ? RestPalette.primary
                      : RestPalette.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(icon),
                child: SizedBox.square(
                  dimension: 46,
                  child: Icon(
                    customMomentIconData(icon),
                    size: 22,
                    color: icon == selected
                        ? RestPalette.background
                        : RestPalette.ink,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Knop met een rand, naast de hoofdknop (bijvoorbeeld "Edit").
class MomentSecondaryButton extends StatelessWidget {
  const MomentSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Rood, voor iets dat niet terug te draaien is.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? RestPalette.danger : RestPalette.primary;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        backgroundColor:
            danger ? RestPalette.danger.withValues(alpha: 0.06) : null,
        side: BorderSide(
          color: danger
              ? RestPalette.danger.withValues(alpha: 0.4)
              : RestPalette.border,
        ),
        shape: const StadiumBorder(),
        minimumSize: const Size(double.infinity, 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: RestType.sans(16, color: color, weight: FontWeight.w600),
      ),
    );
  }
}

/// Knop zonder rand, zoals "Cancel" onder de hoofdknop.
class MomentGhostButton extends StatelessWidget {
  const MomentGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: RestPalette.ink,
          minimumSize: const Size(double.infinity, 52),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: RestType.sans(16, weight: FontWeight.w600),
        ),
      );
}
