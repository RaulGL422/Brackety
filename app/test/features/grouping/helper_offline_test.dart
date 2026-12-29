import 'dart:convert';
import 'dart:typed_data';

import 'package:brackety/features/auth/state/session_controller.dart';
import 'package:brackety/features/group_standings/data/group_remark.dart';
import 'package:brackety/features/group_standings/state/group_remarks.dart';
import 'package:brackety/features/group_standings/state/podium_deliveries.dart';
import 'package:brackety/features/grouping/state/helper_queue.dart';
import 'package:brackety/features/offline/data/offline_get_cache.dart';
import 'package:brackety/features/offline/data/offline_store.dart';
import 'package:brackety/features/offline/state/offline_sync.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/offline_fakes.dart';

/// A server that can be unreachable, answers GETs with [lists] and POSTs with [postStatus].
class _Server implements HttpClientAdapter {
  var down = false;
  var postStatus = 201;

  /// The event the superadmin has blocked: it refuses every change.
  String? blockedEvent;
  final lists = <String, Object?>{};
  final posted = <String>[];
  var gets = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method == 'GET') gets++;
    if (down) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'unreachable',
      );
    }
    if (options.method == 'POST') {
      if (blockedEvent case final id?
          when options.path.startsWith('/api/v1/events/$id/')) {
        return ResponseBody.fromString(
          '{"code":"EVENT_BLOCKED"}',
          409,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
      posted.add(options.path);
      return ResponseBody.fromString(
        options.path.endsWith('/remarks')
            ? '{"reasons":[],"remarks":[]}'
            : '{}',
        postStatus,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(lists[options.path] ?? {}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late MemoryOfflineStore store;

  ProviderContainer device() {
    final container = ProviderContainer(
      overrides: [
        ...sessionOverrides(FakeAuthApi(signedIn: true)),
        offlineStoreProvider.overrideWithValue(store),
        apiProvider.overrideWith((ref) {
          final dio = Dio(BaseOptions(baseUrl: 'http://hall'))
            ..httpClientAdapter = server;
          dio.interceptors.add(OfflineGetCache(ref));
          return dio;
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    server = _Server();
    store = MemoryOfflineStore();
  });

  test('the lists a helper reads come from the device without network', () async {
    const path = '/api/v1/events/e1/categories/c1/participants';
    server.lists[path] = [
      {'id': 'p1'},
    ];
    final container = device();
    final api = container.read(apiProvider);

    expect((await api.get<Object?>(path)).data, [
      {'id': 'p1'},
    ]);
    server.down = true;
    final offline = await api.get<Object?>(path);
    expect(offline.data, [
      {'id': 'p1'},
    ]);
    expect(offline.extra['offline'], isTrue);
    expect(container.read(offlineSyncProvider).connected, isFalse);

    // Known to be offline: straight from the device, without asking the server.
    final before = server.gets;
    expect((await api.get<Object?>(path)).data, isNotNull);
    expect(server.gets, before);
  });

  test('«Premios entregados» without network: the last mark goes when the '
      'server answers again', () async {
    final container = device();
    final deliveries = container.read(podiumDeliveriesProvider.notifier);
    container.read(offlineSyncProvider);
    server.down = true;

    expect(await deliveries.mark('e1', 'g1', true), isTrue);
    expect(await deliveries.mark('e1', 'g1', false), isTrue);
    await deliveries.mark('e1', 'g2', true);
    expect(container.read(podiumDeliveriesProvider), {
      'e1/g1': false,
      'e1/g2': true,
    });
    expect(store.docs['podium-deliveries'], hasLength(2));

    server.down = false;
    container.read(offlineSyncProvider.notifier).reportResponse();
    await pumpEventQueue(times: 200);

    expect(server.posted, [
      '/api/v1/events/e1/podiums/g1/delivered',
      '/api/v1/events/e1/podiums/g2/delivered',
    ]);
    expect(container.read(podiumDeliveriesProvider), isEmpty);
    expect(store.docs['podium-deliveries'], isEmpty);
  });

  test('a delivery the server refuses is dropped and reported', () async {
    final container = device();
    final deliveries = container.read(podiumDeliveriesProvider.notifier);
    server.postStatus = 409;

    expect(await deliveries.mark('e1', 'g1', true), isFalse);
    expect(container.read(podiumDeliveriesProvider), isEmpty);
  });

  test(
    'a group made without network goes when the server answers again',
    () async {
      final container = device();
      final queue = container.read(helperQueueProvider.notifier);
      container.read(offlineSyncProvider);
      server.down = true;

      await queue.add(
        path: '/api/v1/events/e1/groups',
        body: {'categoryId': 'c1'},
        label: 'el grupo de Ana',
        people: ['p1', 'p2'],
      );
      await queue.send();
      expect(container.read(helperQueueProvider).people, {'p1', 'p2'});
      expect(store.docs['helper-queue'], hasLength(1));

      server.down = false;
      container.read(offlineSyncProvider.notifier).reportResponse();
      await pumpEventQueue();

      expect(server.posted, ['/api/v1/events/e1/groups']);
      expect(container.read(helperQueueProvider).pending, isEmpty);
      expect(container.read(helperQueueProvider).results.single, (
        label: 'el grupo de Ana',
        created: true,
      ));
    },
  );

  test(
    'a queued group someone else took meanwhile is dropped and reported',
    () async {
      final container = device();
      final queue = container.read(helperQueueProvider.notifier);
      server.postStatus = 409;

      await queue.add(
        path: '/api/v1/events/e1/groups',
        body: {'categoryId': 'c1'},
        label: 'el grupo de Ana',
      );
      await queue.send();

      expect(container.read(helperQueueProvider).pending, isEmpty);
      expect(
        container.read(helperQueueProvider).results.single.created,
        isFalse,
      );
    },
  );

  group('what waits when the event is blocked', () {
    test('groups wait, those of another event go, and then they go', () async {
      final container = device();
      final queue = container.read(helperQueueProvider.notifier);
      server.blockedEvent = 'e1';
      for (final id in ['e1', 'e2']) {
        await queue.add(
          path: '/api/v1/events/$id/groups',
          body: {'categoryId': 'c1'},
          label: id,
        );
      }

      await queue.send();
      expect(server.posted, ['/api/v1/events/e2/groups']);
      expect(container.read(helperQueueProvider).pending.single.label, 'e1');
      expect(store.docs['helper-queue'], hasLength(1));

      server.blockedEvent = null;
      await queue.send();
      expect(server.posted.last, '/api/v1/events/e1/groups');
      expect(container.read(helperQueueProvider).pending, isEmpty);
    });

    test(
      'deliveries wait, those of another event go, and then they go',
      () async {
        final container = device();
        final deliveries = container.read(podiumDeliveriesProvider.notifier);
        container.read(offlineSyncProvider);
        server.down = true;
        await deliveries.mark('e1', 'g1', true);
        await deliveries.mark('e2', 'g2', true);
        server
          ..down = false
          ..blockedEvent = 'e1';

        await deliveries.send();
        expect(server.posted, ['/api/v1/events/e2/podiums/g2/delivered']);
        expect(container.read(podiumDeliveriesProvider), {'e1/g1': true});

        server.blockedEvent = null;
        await deliveries.send();
        expect(server.posted.last, '/api/v1/events/e1/podiums/g1/delivered');
        expect(container.read(podiumDeliveriesProvider), isEmpty);
      },
    );

    test('a delivery made now is refused, not promised for later', () async {
      final container = device();
      final deliveries = container.read(podiumDeliveriesProvider.notifier);
      server.blockedEvent = 'e1';

      expect(await deliveries.mark('e1', 'g1', true), isFalse);
      expect(container.read(podiumDeliveriesProvider), isEmpty);
    });

    test('warnings wait and go once it is unblocked', () async {
      final container = device();
      final remarks = container.read(pendingRemarksProvider.notifier);
      container.read(offlineSyncProvider);
      server.down = true;
      await remarks.add(
        const PendingRemark(
          eventId: 'e1',
          groupId: 'g1',
          id: 'r1',
          competitorId: 'p1',
          kind: RemarkKind.warning,
          text: 'Protesta',
        ),
      );
      server
        ..down = false
        ..blockedEvent = 'e1';

      await remarks.send();
      expect(server.posted, isEmpty);
      expect(container.read(pendingRemarksProvider), hasLength(1));

      server.blockedEvent = null;
      await remarks.send();
      expect(server.posted, hasLength(1));
      expect(container.read(pendingRemarksProvider), isEmpty);
    });
  });
}
