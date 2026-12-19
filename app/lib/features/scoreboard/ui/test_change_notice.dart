import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';
import '../../rulebook/rulebook_ui.dart';

/// The group tests this device already announced: one notice per group and test, however the
/// matches of several categories alternate on the mat (Raul, 2026-12-18).
final announcedTestsProvider = NotifierProvider<AnnouncedTests, Set<String>>(
  AnnouncedTests.new,
);

class AnnouncedTests extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void add(String key) => state = {...state, key};
}

/// The group and test [view] opens when it is the group's first match of a test after the
/// first, not started yet; else null.
String? newTestKey(MatchView view) {
  final progress = view.progress;
  final test = progress?.test;
  if (test == null || test < 2 || progress!.match != 1) return null;
  if (view.started || view.finished || view.test == null) return null;
  return '${view.eventId}/${view.groupNumber}/$test';
}

/// Over the board, the first match of a new test in a group: its name and rules, and nothing
/// can be scored until «Empezar» (simulacro del 2026-12-18: the same pairs again looked like
/// the same test). Vibrates once when it shows.
class TestChangeNotice extends ConsumerStatefulWidget {
  const TestChangeNotice({super.key, required this.view, required this.child});

  final MatchView view;
  final Widget child;

  @override
  ConsumerState<TestChangeNotice> createState() => _TestChangeNoticeState();
}

class _TestChangeNoticeState extends ConsumerState<TestChangeNotice> {
  String? _buzzed;

  @override
  Widget build(BuildContext context) {
    final key = newTestKey(widget.view);
    final show =
        key != null && !ref.watch(announcedTestsProvider).contains(key);
    if (show && _buzzed != key) {
      _buzzed = key;
      unawaited(HapticFeedback.vibrate());
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        // A screen reader cannot reach the board under the notice either.
        ExcludeSemantics(excluding: show, child: widget.child),
        if (show)
          _Notice(
            view: widget.view,
            onStart: () => ref.read(announcedTestsProvider.notifier).add(key),
          ),
      ],
    );
  }
}

class _Notice extends ConsumerWidget {
  const _Notice({required this.view, required this.onStart});

  final MatchView view;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final test = view.test!;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: l10n.testChangeTitle,
      child: Material(
        color: colors.band,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.readingMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.m,
                  children: [
                    _Heading(view: view),
                    _Rules(view: view),
                    const SizedBox(height: AppSpacing.s),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.onBand,
                        foregroundColor: colors.band,
                        minimumSize: const Size.fromHeight(
                          AppSizes.buttonHeight,
                        ),
                      ),
                      onPressed: onStart,
                      child: Text(l10n.testChangeStart(test)),
                    ),
                    if (view.eventId case final eventId?
                        when hasRulebooks(ref, eventId))
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.onBand,
                          side: BorderSide(color: colors.onBand),
                          minimumSize: const Size.fromHeight(
                            AppSizes.touchTarget,
                          ),
                        ),
                        onPressed: () =>
                            openTestRulebook(context, ref, eventId, test),
                        child: Text(l10n.rulebookOpen),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The new test's rules at a glance: time, what wins and what scores.
class _Rules extends StatelessWidget {
  const _Rules({required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    Widget fact(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.bodyMedium?.copyWith(
            color: colors.onBand.withValues(alpha: 0.75),
          ),
        ),
        Text(value, style: text.titleMedium?.copyWith(color: colors.onBand)),
      ],
    );
    final actions = [
      for (final a in view.scoring.actions) '${a.label} +${a.value}',
    ].join(' · ');
    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.m,
      children: [
        fact(
          l10n.testChangeTime,
          view.length == Duration.zero
              ? l10n.testChangeNoClock
              : clockText(view.length),
        ),
        if (view.pointsLimit > 0)
          fact(l10n.testChangeWins, l10n.testChangeWinsAt(view.pointsLimit)),
        if (actions.isNotEmpty) fact(l10n.testChangeScores, actions),
      ],
    );
  }
}

/// «Cambia la prueba», which test of how many, its name big and that the pairs repeat.
class _Heading extends StatelessWidget {
  const _Heading({required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final test = view.test!;
    final progress = view.progress!;
    final muted = text.bodyMedium?.copyWith(
      color: colors.onBand.withValues(alpha: 0.75),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Chip(
            avatar: Icon(Icons.swap_horiz, color: colors.onWarningContainer),
            label: Text(l10n.testChangeTitle),
            labelStyle: text.labelLarge?.copyWith(
              color: colors.onWarningContainer,
              fontWeight: FontWeight.w700,
            ),
            backgroundColor: colors.warningContainer,
            side: BorderSide.none,
          ),
        ),
        Text(
          l10n.testChangeWhere(
            progress.test!,
            progress.tests ?? progress.test!,
            view.groupNumber,
          ),
          style: muted,
        ),
        Text(test, style: text.displayMedium?.copyWith(color: colors.onBand)),
        Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: colors.warningContainer,
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Text(
            l10n.testChangeSamePairs,
            style: text.titleMedium?.copyWith(color: colors.onWarningContainer),
          ),
        ),
      ],
    );
  }
}
