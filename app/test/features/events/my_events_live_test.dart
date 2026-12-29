import 'dart:convert';
import 'dart:typed_data';

import 'package:brackety/features/auth/state/session_controller.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/live_fakes.dart';

class _Events implements HttpClientAdapter {
  List<Map<String, Object?>> events = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(events),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _event(
  String id, {
  String phase = 'IN_PROGRESS',
  bool blocked = false,
}) => {
  'id': id,
  'name': id,
  'date': '2026-12-20',
  'roles': ['CLUB'],
  'permissions': <String>[],
  'phaseState': phase,
  'blocked': blocked,
};

void main() {
  // The club's list, with no screen of the event open (Raul, 2026-12-29).
  testWidgets('the superadmin blocks and deletes an event: the club sees it at '
      'once', (tester) async {
    final server = _Events()
      ..events = [_event('e1'), _event('old', phase: 'FINISHED')];
    final live = FakeLiveServer();
    final container = ProviderContainer(
      overrides: [
        ...sessionOverrides(FakeAuthApi(signedIn: true), live: live.connect),
        apiProvider.overrideWithValue(
          Dio(BaseOptions(baseUrl: 'http://hall'))..httpClientAdapter = server,
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionProvider, (_, _) {});
    container.listen(myEventsProvider, (_, _) {});
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    await settle();
    expect(container.read(eventBlockedProvider('e1')), isFalse);
    expect(live.open.single.watching, {'config:e1'});

    server.events = [_event('e1', blocked: true)];
    live.push({'config:e1'});
    await settle();
    expect(container.read(myEventsProvider).value!.single.blocked, isTrue);

    server.events = [];
    live.push({'config:e1'});
    await settle();
    expect(container.read(myEventsProvider).value, isEmpty);
    container.dispose();
    await tester.pump(const Duration(minutes: 1));
  });
}
