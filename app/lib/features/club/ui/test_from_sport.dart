import '../../events/data/event_test.dart';
import '../../league/data/league_models.dart';

/// A test with a sport's rules ([Sport.template]), named after it.
EventTest testFromSport(Sport sport, String language) {
  final t = sport.template!;
  return EventTest(
    name: sport.name(language),
    matchLength: Duration(seconds: t['matchSeconds'] as int),
    pointsLimit: t['pointsLimit'] as int,
    scoring: t['scoring'] as Map<String, dynamic>,
    minRestSeconds: t['minRestSeconds'] as int?,
    sportCode: sport.code,
  );
}
