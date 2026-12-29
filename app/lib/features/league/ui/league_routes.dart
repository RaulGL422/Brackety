import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../events/ui/blocked_event.dart';
import 'league_prizes_screen.dart';
import 'league_screen.dart';
import 'league_settings_screen.dart';

/// The league's screen, its settings and its prize delivery. The event in the address: any phase of it.
List<GoRoute> leagueRoutes() => [
  eventRoute(
    '/leagues/:eventId/prizes',
    (eventId, _) => LeaguePrizesScreen(eventId: eventId),
  ),
  eventRoute(
    '/leagues/:eventId/settings',
    onlyToChange: true,
    (eventId, _) => LeagueSettingsScreen(eventId: eventId),
  ),
  eventRoute(
    '/leagues/:eventId/settings/:page',
    onlyToChange: true,
    (eventId, state) => LeagueSettingsScreen(
      eventId: eventId,
      page: state.pathParameters['page'],
    ),
  ),
  eventRoute(
    '/leagues/:eventId',
    (eventId, _) => LeagueScreen(key: ValueKey(eventId), eventId: eventId),
  ),
];
