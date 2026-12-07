import 'dart:io' as io;
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/database/app_database.dart';
import 'package:rest4more/data/moments/custom_moments.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/repositories/custom_moment_repository.dart';
import 'package:rest4more/l10n/app_localizations.dart';
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'custom_moment_widgets.dart';
import 'duration_sheet.dart';
import 'moment_apps_section.dart';
import 'moments_form_widgets.dart';
import 'today_screen.dart' show RestPalette, RestType;

/// Wat er in het formulier staat; om te zien of er iets veranderd is.
typedef _Values = ({
  String name,
  String description,
  CustomMomentIcon icon,
  int minutes,
  Set<String> android,
  Uint8List? ios,
});

bool _same(_Values a, _Values b) =>
    a.name == b.name &&
    a.description == b.description &&
    a.icon == b.icon &&
    a.minutes == b.minutes &&
    const SetEquality<String>().equals(a.android, b.android) &&
    const ListEquality<int>().equals(a.ios, b.ios);

/// Een eigen moment maken of, met [moment], aanpassen. Er wordt pas iets
/// bewaard bij "Save moment"; ook de apps. Weggaan met wijzigingen vraagt
/// eerst of die weg mogen.
///
/// Geeft het bewaarde moment terug, of null als er niets bewaard is.
class CustomMomentFormScreen extends ConsumerStatefulWidget {
  const CustomMomentFormScreen({super.key, this.moment, this.isIos});

  final CustomMoment? moment;

  /// Voor tests; standaard het echte platform.
  final bool? isIos;

  @override
  ConsumerState<CustomMomentFormScreen> createState() =>
      _CustomMomentFormScreenState();
}

class _CustomMomentFormScreenState
    extends ConsumerState<CustomMomentFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  final _nameFocus = FocusNode();
  late CustomMomentIcon _icon;
  late int _minutes;
  late bool _custom;
  Set<String> _android = {};
  Uint8List? _ios;

  /// De waarden bij het openen, na het laden van de apps.
  late _Values _initial;

  /// Of de naam al eens is aangeraakt; pas dan staat de fout er.
  bool _nameTouched = false;
  bool _saving = false;

  /// Of weggaan zonder vragen mag (na bewaren of na "Discard").
  bool _leave = false;

  bool get _isIos => widget.isIos ?? io.Platform.isIOS;

  _Values get _values => (
        name: _name.text.trim(),
        description: _description.text.trim(),
        icon: _icon,
        minutes: _minutes,
        android: _android,
        ios: _ios,
      );

  bool get _dirty => !_same(_values, _initial);

  bool get _valid => CustomMomentLimits.cleanName(_name.text) != null;

  @override
  void initState() {
    super.initState();
    final m = widget.moment;
    _name = TextEditingController(text: m?.name ?? '');
    _description = TextEditingController(text: m?.description ?? '');
    _icon = m?.icon ?? CustomMomentIcon.sprout;
    _minutes = m?.minutes ?? CustomMomentLimits.defaultMinutes;
    _custom = !CustomMomentLimits.presets.contains(_minutes);
    _initial = _values;
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus && !_nameTouched) {
        setState(() => _nameTouched = true);
      }
    });
    if (m != null) _loadApps(m);
  }

  Future<void> _loadApps(CustomMoment m) async {
    final service = ref.read(momentProfileServiceProvider);
    final profile = await service.findById(m.blockProfileId);
    final ios = await service.iosSelectionById(m.blockProfileId);
    if (!mounted) return;
    setState(() {
      _android = MomentProfileService.androidPackages(profile);
      _ios = ios;
      _initial = (
        name: _initial.name,
        description: _initial.description,
        icon: _initial.icon,
        minutes: _initial.minutes,
        android: _android,
        ios: _ios,
      );
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _pickCustom() async {
    final picked = await showDurationSheet(context, initialMinutes: _minutes);
    if (picked == null || !mounted) return;
    setState(() {
      _custom = true;
      _minutes = picked;
    });
  }

  Future<void> _chooseApps() async {
    final l10n = AppLocalizations.of(context);
    await chooseCustomMomentApps(
      context,
      current: (android: _android, ios: _ios),
      momentName: CustomMomentLimits.cleanName(_name.text) ??
          l10n.customMomentFallbackName,
      onChanged: (apps) {
        if (!mounted) return;
        setState(() {
          _android = apps.android;
          _ios = apps.ios;
        });
      },
      onMessage: _say,
    );
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final draft = CustomMomentDraft(
      name: _name.text,
      description: _description.text,
      icon: _icon,
      minutes: _minutes,
      androidPackages: _android,
      iosSelection: _ios,
    );
    final repo = ref.read(customMomentRepositoryProvider);
    try {
      final saved = widget.moment == null
          ? await repo.create(draft)
          : await repo.update(widget.moment!.id, draft);
      if (!mounted) return;
      _leave = true;
      Navigator.of(context).pop(saved);
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      _say(
        AppLocalizations.of(context).couldNotSaveMoment(
          CustomMomentLimits.cleanName(_name.text) ??
              AppLocalizations.of(context).customMomentFallbackName,
        ),
      );
    }
  }

  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: RestPalette.background,
        title: Text(l10n.discardChangesTitle, style: RestType.serif(26)),
        content: Text(l10n.discardChangesBody, style: RestType.sans(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: RestPalette.danger),
            child: Text(l10n.discardAction),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    _leave = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nameError = _nameTouched && !_valid ? l10n.momentNameRequired : null;
    final appsChosen = _isIos ? _ios != null : _android.isNotEmpty;
    return PopScope(
      canPop: _leave || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: MomentPage(
        title: widget.moment == null ? l10n.newMomentTitle : l10n.editMomentTitle,
        subtitle: l10n.newMomentSubtitle,
        children: [
          _FieldLabel(l10n.momentNameLabel),
          TextField(
            key: const ValueKey('custom-moment-name'),
            controller: _name,
            focusNode: _nameFocus,
            maxLength: CustomMomentLimits.nameMax,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {
              if (_name.text.isNotEmpty) _nameTouched = true;
            }),
            style: RestType.sans(16),
            decoration: _decoration(hint: l10n.momentNameHint, error: nameError),
          ),
          const SizedBox(height: 8),
          _FieldLabel(l10n.momentDescriptionLabel),
          TextField(
            key: const ValueKey('custom-moment-description'),
            controller: _description,
            maxLength: CustomMomentLimits.descriptionMax,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            style: RestType.sans(16),
            decoration: _decoration(hint: l10n.momentDescriptionHint),
          ),
          const SizedBox(height: 16),
          MomentSection(
            title: l10n.momentIconLabel,
            child: CustomMomentIconPicker(
              selected: _icon,
              onSelected: (i) => setState(() => _icon = i),
            ),
          ),
          MomentSection(
            title: l10n.howLong,
            note: l10n.customDurationNote,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ChoiceChips<int?>(
                  options: [...CustomMomentLimits.presets, null],
                  selected: _custom ? null : _minutes,
                  onSelected: (m) {
                    if (m == null) {
                      _pickCustom();
                    } else {
                      setState(() {
                        _custom = false;
                        _minutes = m;
                      });
                    }
                  },
                  labelOf: (m) =>
                      m == null ? l10n.presetCustom : localizedDuration(l10n, m),
                ),
                if (_custom) ...[
                  const SizedBox(height: 14),
                  DurationField(
                    minutes: _minutes,
                    onChanged: (m) => setState(() => _minutes = m),
                  ),
                ],
              ],
            ),
          ),
          MomentSection(
            title: l10n.appsToBlock,
            note: l10n.customMomentAppsNote,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    !appsChosen
                        ? l10n.noAppsChosen
                        : _isIos
                            ? l10n.appsChosen
                            : l10n.appsChosenCount(_android.length),
                    style: RestType.sans(15),
                  ),
                ),
                OutlinedButton(
                  onPressed: _chooseApps,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: RestPalette.primary,
                    side: const BorderSide(color: RestPalette.border),
                    backgroundColor: RestPalette.background,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(44, 44),
                  ),
                  child: Text(
                    appsChosen ? l10n.change : l10n.chooseApps,
                    style: RestType.sans(
                      14,
                      color: RestPalette.primary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          MomentPrimaryButton(
            label: l10n.saveMoment,
            onPressed: _valid && !_saving ? _save : null,
          ),
          const SizedBox(height: 4),
          MomentGhostButton(
            label: l10n.cancel,
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration({required String hint, String? error}) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: RestType.sans(16, color: RestPalette.accent),
      errorText: error,
      errorMaxLines: 3,
      errorStyle: RestType.sans(13, color: RestPalette.danger),
      counterStyle: RestType.sans(12, color: RestPalette.accent),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      enabledBorder: border(RestPalette.border),
      focusedBorder: border(RestPalette.primary, 1.5),
      errorBorder: border(RestPalette.danger),
      focusedErrorBorder: border(RestPalette.danger, 1.5),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: RestType.sans(14, weight: FontWeight.w600)),
      );
}
