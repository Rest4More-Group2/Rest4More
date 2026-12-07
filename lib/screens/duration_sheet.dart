import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:rest4more/data/moments/custom_moments.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/l10n/format.dart';

import 'moments_form_widgets.dart' show MomentPrimaryButton;
import 'today_screen.dart' show RestPalette, RestType;

/// Laat de gebruiker een duur kiezen met een uren- en een minutenrol, per
/// minuut, van [minMinutes] tot en met [maxMinutes]. Geeft de gekozen duur in
/// minuten, of null bij annuleren: dan blijft de oude waarde staan.
Future<int?> showDurationSheet(
  BuildContext context, {
  required int initialMinutes,
  int minMinutes = CustomMomentLimits.minMinutes,
  int maxMinutes = CustomMomentLimits.maxMinutes,
}) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: RestPalette.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => DurationSheet(
        initialMinutes: initialMinutes,
        minMinutes: minMinutes,
        maxMinutes: maxMinutes,
      ),
    );

class DurationSheet extends StatefulWidget {
  const DurationSheet({
    super.key,
    required this.initialMinutes,
    required this.minMinutes,
    required this.maxMinutes,
  });

  final int initialMinutes;
  final int minMinutes;
  final int maxMinutes;

  @override
  State<DurationSheet> createState() => _DurationSheetState();
}

class _DurationSheetState extends State<DurationSheet> {
  late int _hours;
  late int _minutes;
  late final FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  List<int> get _hourOptions =>
      durationHourOptions(maxMinutes: widget.maxMinutes);

  List<int> _minuteOptions(int hours) => durationMinuteOptions(
        hours,
        minMinutes: widget.minMinutes,
        maxMinutes: widget.maxMinutes,
      );

  int get _value => durationFromWheels(
        _hours,
        _minutes,
        minMinutes: widget.minMinutes,
        maxMinutes: widget.maxMinutes,
      );

  @override
  void initState() {
    super.initState();
    final start = widget.initialMinutes.clamp(
      widget.minMinutes,
      widget.maxMinutes,
    );
    _hours = start ~/ 60;
    _minutes = start % 60;
    _hourController =
        FixedExtentScrollController(initialItem: _hourOptions.indexOf(_hours));
    _minuteController = FixedExtentScrollController(
      initialItem: _minuteOptions(_hours).indexOf(_minutes),
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _onHours(int index) {
    final hours = _hourOptions[index];
    final options = _minuteOptions(hours);
    // Een minuut die op dit uur niet kan, schuift naar de dichtstbijzijnde
    // die wel kan. Op het hoogste uur is dat 00.
    final minutes = _minutes.clamp(options.first, options.last);
    final old = _minuteController;
    setState(() {
      _hours = hours;
      _minutes = minutes;
      _minuteController = FixedExtentScrollController(
        initialItem: options.indexOf(minutes),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final minuteOptions = _minuteOptions(_hours);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.durationSheetTitle, style: RestType.serif(34)),
            const SizedBox(height: 6),
            Text(
              l10n.durationSheetSubtitle,
              style: RestType.sans(15, color: RestPalette.accent),
            ),
            const SizedBox(height: 20),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Container(
                height: 236,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: RestPalette.surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: RestPalette.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: RestPalette.border),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _Wheel(
                            key: const ValueKey('hours'),
                            label: l10n.durationWheelHours,
                            unit: 'h',
                            controller: _hourController,
                            values: _hourOptions,
                            selected: _hours,
                            onSelected: _onHours,
                          ),
                        ),
                        Expanded(
                          child: _Wheel(
                            // Een nieuwe rol als de keuzes veranderen, zodat
                            // hij op de juiste minuut begint.
                            key: ValueKey(
                              'minutes-${minuteOptions.first}-'
                              '${minuteOptions.last}',
                            ),
                            label: l10n.durationWheelMinutes,
                            unit: 'min',
                            pad: true,
                            controller: _minuteController,
                            values: minuteOptions,
                            selected: _minutes,
                            onSelected: (i) =>
                                setState(() => _minutes = minuteOptions[i]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline,
                    size: 16,
                    color: RestPalette.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.durationSheetNote(
                      localizedDuration(l10n, widget.minMinutes),
                      localizedDuration(l10n, widget.maxMinutes),
                    ),
                    style: RestType.sans(13, color: RestPalette.accent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            MomentPrimaryButton(
              label: l10n.durationSet(localizedDuration(l10n, _value)),
              onPressed: () => Navigator.pop(context, _value),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: RestPalette.ink,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(
                l10n.cancel,
                style: RestType.sans(16, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eén rol met getallen. Het gekozen getal staat groot in de band, met de
/// eenheid ernaast.
class _Wheel extends StatelessWidget {
  const _Wheel({
    super.key,
    required this.label,
    required this.unit,
    required this.controller,
    required this.values,
    required this.selected,
    required this.onSelected,
    this.pad = false,
  });

  final String label;
  final String unit;
  final FixedExtentScrollController controller;
  final List<int> values;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool pad;

  String _text(int v) => pad ? v.toString().padLeft(2, '0') : '$v';

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CupertinoPicker(
              scrollController: controller,
              itemExtent: 44,
              diameterRatio: 1.6,
              squeeze: 1,
              selectionOverlay: const SizedBox.shrink(),
              onSelectedItemChanged: onSelected,
              children: [
                for (final v in values)
                  Center(
                    child: Text(
                      _text(v),
                      style: RestType.serif(v == selected ? 32 : 24).copyWith(
                        color: v == selected
                            ? RestPalette.ink
                            : RestPalette.accent,
                        fontWeight:
                            v == selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
              ],
            ),
            Align(
              alignment: const Alignment(0.75, 0),
              child: IgnorePointer(
                child: Text(
                  unit,
                  style: RestType.sans(13, color: RestPalette.primary),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Toont een gekozen duur, met "Change" om de rollen te openen.
class DurationField extends StatelessWidget {
  const DurationField({
    super.key,
    required this.minutes,
    required this.onChanged,
    this.minMinutes = CustomMomentLimits.minMinutes,
    this.maxMinutes = CustomMomentLimits.maxMinutes,
  });

  final int minutes;
  final ValueChanged<int> onChanged;
  final int minMinutes;
  final int maxMinutes;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDurationSheet(
      context,
      initialMinutes: minutes,
      minMinutes: minMinutes,
      maxMinutes: maxMinutes,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: RestPalette.background,
      shape: const StadiumBorder(side: BorderSide(color: RestPalette.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _pick(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.schedule,
                  size: 20,
                  color: RestPalette.ink,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizedDuration(l10n, minutes),
                    style: RestType.serif(26).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.change,
                  style: RestType.sans(14, color: RestPalette.accent),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: RestPalette.accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
