import 'package:rest4more/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rest4more/data/database/app_database.dart';
import 'package:rest4more/l10n/format.dart';
import 'package:rest4more/providers/repository_providers.dart';

import 'custom_moment_detail_screen.dart';
import 'custom_moment_form_screen.dart';
import 'custom_moment_widgets.dart';

import 'today_screen.dart' show RestPalette, RestType;
import 'moment_intro_screen.dart';
import 'saved_moment_pages.dart';
import 'session_run_screen.dart';
import 'session_setup_screen.dart';
import 'tag_moment_screen.dart';
import 'moments_widgets.dart';

class MomentsScreen extends ConsumerStatefulWidget {
  const MomentsScreen({super.key, this.onStartFocus});

  final VoidCallback? onStartFocus;

  @override
  ConsumerState<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends ConsumerState<MomentsScreen> {
  String? _selected;

  void _open(String id, WidgetBuilder builder) {
    setState(() => _selected = id);
    Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: builder));
  }

  /// Start een sessie met timer. De setup-pagina wordt vervangen door de
  /// lopende sessie, zodat Terug niet naar de instellingen springt.
  void _startRun(FocusSetup setup) {
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => SessionRunScreen(setup: setup)),
    );
  }

  /// Start een eigen moment. De detailpagina wordt vervangen door de lopende
  /// sessie.
  void _startCustom(CustomMoment moment) {
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => SessionRunScreen(custom: moment)),
    );
  }

  void _create() {
    setState(() => _selected = 'create');
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const CustomMomentFormScreen()),
    );
  }

  List<Widget> _customSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final customs = ref.watch(customMomentsProvider).value ?? const [];
    return [
      const SizedBox(height: 20),
      Semantics(
        header: true,
        child: Text(
          l10n.yourMoments.toUpperCase(),
          style: RestType.sans(
            13,
            color: RestPalette.accent,
            weight: FontWeight.w600,
          ).copyWith(letterSpacing: 1.2),
        ),
      ),
      const SizedBox(height: 10),
      for (final m in customs) ...[
        _momentCard(
          id: 'custom-${m.id}',
          title: m.name,
          icon: Icon(
            customMomentIconData(m.icon),
            color: RestPalette.primary,
            size: 22,
          ),
          description: m.description,
          pills: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              MomentPill(label: l10n.customMomentPill, filled: true),
              MomentPill(
                label: localizedDuration(l10n, m.minutes),
                icon: Icons.schedule,
              ),
            ],
          ),
          builder: (_) => CustomMomentDetailScreen(
            momentId: m.id,
            onStart: _startCustom,
          ),
        ),
        const SizedBox(height: 8),
      ],
      _createCard(context),
    ];
  }

  Widget _createCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: DashedOutline(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _create,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: RestPalette.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      color: RestPalette.background,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.createMomentTitle, style: RestType.serif(23)),
                        const SizedBox(height: 4),
                        Text(
                          l10n.createMomentHint,
                          style: RestType.sans(14, color: RestPalette.accent),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RestPalette.background,
    body: SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppLocalizations.of(context).tabMoments, style: RestType.serif(40)),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).momentsSubtitle,
                  style: RestType.sans(
                    16,
                    color: RestPalette.accent,
                  ),
                ),
                const SizedBox(height: 8),
                _momentCard(
                  id: 'focus',
                  title: MomentIntro.focus.title(AppLocalizations.of(context)),
                  iconIndex: MomentIntro.focus.iconIndex,
                  description: MomentIntro.focus.description(AppLocalizations.of(context)),
                  builder: (_) => MomentIntroScreen(
                    intro: MomentIntro.focus,
                    next: (_) => SessionSetupScreen(
                      kind: SessionKind.focus,
                      onStart: _startRun,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _momentCard(
                  id: 'reading',
                  title: MomentIntro.reading.title(AppLocalizations.of(context)),
                  iconIndex: MomentIntro.reading.iconIndex,
                  description: MomentIntro.reading.description(AppLocalizations.of(context)),
                  builder: (_) => MomentIntroScreen(
                    intro: MomentIntro.reading,
                    next: (_) => SessionSetupScreen(
                      kind: SessionKind.reading,
                      onStart: _startRun,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _momentCard(
                  id: 'tag',
                  title: AppLocalizations.of(context).momentTagTitle,
                  iconIndex: 4,
                  description:
                      AppLocalizations.of(context).momentTagDescription,
                  builder: (_) => const TagMomentScreen(),
                ),
                const SizedBox(height: 8),
                _momentCard(
                  id: 'window',
                  title: MomentIntro.window.title(AppLocalizations.of(context)),
                  iconIndex: MomentIntro.window.iconIndex,
                  description: MomentIntro.window.description(AppLocalizations.of(context)),
                  builder: (_) => MomentIntroScreen(
                    intro: MomentIntro.window,
                    next: (_) => const SavedFixedWindowScreen(),
                  ),
                ),
                const SizedBox(height: 8),
                _momentCard(
                  id: 'evening',
                  title: MomentIntro.evening.title(AppLocalizations.of(context)),
                  iconIndex: MomentIntro.evening.iconIndex,
                  description: MomentIntro.evening.description(AppLocalizations.of(context)),
                  builder: (_) => MomentIntroScreen(
                    intro: MomentIntro.evening,
                    next: (_) => const SavedEveningScreen(),
                  ),
                ),
                const SizedBox(height: 8),
                _momentCard(
                  id: 'morning',
                  title: MomentIntro.morning.title(AppLocalizations.of(context)),
                  iconIndex: MomentIntro.morning.iconIndex,
                  description: MomentIntro.morning.description(AppLocalizations.of(context)),
                  builder: (_) => MomentIntroScreen(
                    intro: MomentIntro.morning,
                    next: (_) => const SavedMorningScreen(),
                  ),
                ),
                ..._customSection(context),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _momentCard({
    required String id,
    required String title,
    int iconIndex = 0,
    Widget? icon,
    required String? description,
    Widget? pills,
    required WidgetBuilder builder,
  }) {
    final selected = _selected == id;
    return Semantics(
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: RestPalette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? RestPalette.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _open(id, builder),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: RestType.serif(23).copyWith(
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      AnimatedScale(
                        scale: selected ? 1.12 : 1,
                        duration: const Duration(milliseconds: 220),
                        child: icon ??
                            RestMomentIcon(
                              index: iconIndex,
                              color: RestPalette.primary,
                              size: 20,
                            ),
                      ),
                    ],
                  ),
                  if (pills != null) ...[
                    const SizedBox(height: 8),
                    pills,
                  ],
                  if (description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RestType.sans(14, color: RestPalette.accent),
                    ),
                  ],
                  const SizedBox(height: 2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => _open(id, builder),
                      style: TextButton.styleFrom(
                        foregroundColor: RestPalette.primary,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 32),
                      ),
                      child: Row(
                        children: [
                          Text(
                            AppLocalizations.of(context).begin,
                            style: RestType.sans(
                              15,
                              color: RestPalette.primary,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.chevron_right, size: 24),
                        ],
                      ),
                    ),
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
