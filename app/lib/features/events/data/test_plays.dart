import '../../match/data/scoring.dart';
import 'event_category.dart';
import 'event_settings.dart';
import 'event_test.dart';

/// Each test with who plays it and how, as the server keeps it (docs/producto/asistente-eventos.md):
/// the format lives on the categories, so a test's is its first category's; a category that
/// differs, in team size or with its own variant, says so in its play.
List<EventTest> testsWithPlays(EventSettings s) => [
  for (final t in s.tests) _withPlays(s, t),
];

EventTest _withPlays(EventSettings s, EventTest t) {
  final variants = [
    for (final v in s.variants)
      if (v.variantOf == t.id) v,
  ];
  final ids = {t.id, for (final v in variants) v.id};
  final playing = [
    for (final c in s.categories)
      if (c.testIds.any(ids.contains)) c,
  ];
  final first = playing.firstOrNull;
  final format = TestFormat(
    teamSize: first?.teamSize,
    minGroupSize: first?.minGroupSize ?? 3,
    maxGroupSize: first?.maxGroupSize ?? 5,
    returnLeg: first?.returnLeg ?? false,
    sharedMats: first?.matMode == MatMode.shared,
  );
  return t.withPlays(format, [
    for (final c in playing)
      _play(
        c,
        t,
        format,
        variants.where((v) => v.categoryId == c.id).firstOrNull,
      ),
  ]);
}

TestPlay _play(
  EventCategory c,
  EventTest t,
  TestFormat format,
  EventTest? variant,
) => TestPlay(
  category: c.id!,
  teamSize: c.teamSize == format.teamSize ? null : (c.teamSize ?? 1),
  matchLength: variant == null || variant.matchLength == t.matchLength
      ? null
      : variant.matchLength,
  pointsLimit: variant == null || variant.pointsLimit == t.pointsLimit
      ? null
      : variant.pointsLimit,
  actions: variant == null || _same(variant.actions, t.actions)
      ? null
      : variant.actions,
);

bool _same(List<ScoringAction> a, List<ScoringAction> b) =>
    a.length == b.length &&
    [
      for (var i = 0; i < a.length; i++)
        a[i].toJson().toString() == b[i].toJson().toString(),
    ].every((same) => same);
