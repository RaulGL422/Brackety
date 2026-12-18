import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/short_ids.dart';
import 'league_prizes_screen.dart';
import 'league_screen.dart';
import 'league_settings_screen.dart';

/// The league's screen, its settings and its prize delivery. [eventId]: any phase of it.
List<GoRoute> leagueRoutes() => [
  GoRoute(
    path: '/leagues/:eventId/prizes',
    builder: (_, state) =>
        LeaguePrizesScreen(eventId: longId(state.pathParameters['eventId']!)),
  ),
  GoRoute(
    path: '/leagues/:eventId/settings',
    builder: (_, state) =>
        LeagueSettingsScreen(eventId: longId(state.pathParameters['eventId']!)),
  ),
  GoRoute(
    path: '/leagues/:eventId/settings/:page',
    builder: (_, state) => LeagueSettingsScreen(
      eventId: longId(state.pathParameters['eventId']!),
      page: state.pathParameters['page'],
    ),
  ),
  GoRoute(
    path: '/leagues/:eventId',
    builder: (_, state) => LeagueScreen(
      key: ValueKey(state.pathParameters['eventId']),
      eventId: longId(state.pathParameters['eventId']!),
    ),
  ),
];
