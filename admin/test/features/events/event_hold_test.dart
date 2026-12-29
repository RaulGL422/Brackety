import 'package:brackety_admin/features/events/data/events_api.dart';
import 'package:brackety_admin/features/events/state/events_controller.dart';
import 'package:brackety_admin/features/import_event/data/import_event_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../import_event/import_event_dialog_test.dart' show FakeImportEventApi;

/// One event whose hold the operations change, as the server does.
class _Server extends Fake implements EventsApi, EventHoldApi {
  _Server({this.hold = const EventHold(ownerAccountId: 'c0')});

  EventHold hold;
  DioException? error;
  final calls = <String>[];
  EventChange? changed;

  @override
  Future<String?> resetPackage() async => null;

  @override
  Future<AdminEventPage> list({required int page, int size = 20}) async =>
      AdminEventPage(
        items: [
          AdminEventRow(
            id: 'e1',
            name: 'Trofeo',
            date: DateTime(2026, 12, 20),
            ownerEmail: 'club0',
            mats: 3,
            entries: 36,
            groups: 1,
            matchesFinished: 1,
            matches: 4,
            phase: EventPhase.inProgress,
            blocked: hold.blocked,
            deletesOn: hold.deletesOn,
          ),
        ],
        page: 0,
        size: 20,
        total: 1,
      );

  @override
  Future<AdminEventDetail> detail(String eventId) async => AdminEventDetail(
    id: eventId,
    name: 'Trofeo',
    date: DateTime(2026, 12, 20),
    ownerEmail: 'club0',
    entries: 36,
    mats: const [AdminMat(id: 'm1', number: 1, matManager: 'arbitro1')],
    groups: const [],
    phase: EventPhase.inProgress,
    hold: hold,
  );

  Future<void> _call(String what, EventHold after) async {
    if (error case final e?) throw e;
    calls.add(what);
    hold = after;
  }

  @override
  Future<void> block(String eventId, String reason) => _call(
    'block: $reason',
    EventHold(ownerAccountId: 'c0', blockedAt: DateTime(2026, 12, 29)),
  );

  @override
  Future<void> unblock(String eventId, String reason) =>
      _call('unblock: $reason', const EventHold(ownerAccountId: 'c0'));

  @override
  Future<void> delete(String eventId, String reason) => _call(
    'delete: $reason',
    EventHold(ownerAccountId: 'c0', deletesOn: DateTime(2027, 1, 28)),
  );

  @override
  Future<void> restore(String eventId, String reason) =>
      _call('restore: $reason', const EventHold(ownerAccountId: 'c0'));

  @override
  Future<void> change(String eventId, EventChange change) async {
    if (error case final e?) throw e;
    changed = change;
  }
}

void main() {
  Future<void> open(WidgetTester tester, _Server server) async {
    await pumpAdmin(
      tester,
      location: '/events',
      overrides: [
        eventsApiProvider.overrideWithValue(server),
        eventHoldApiProvider.overrideWithValue(server),
        importEventApiProvider.overrideWithValue(FakeImportEventApi()),
      ],
    );
    await tester.tap(find.text('Trofeo'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(TextField, label),
  );

  FilledButton confirm(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, label),
        ),
      );

  Future<void> operate(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tapText(tester, label);
    await tester.enterText(field('Reason'), 'Un aviso');
    await tester.pump();
  }

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('blocks and unblocks the event on $device', (tester) async {
      useSize(tester, size);
      final server = _Server();
      await open(tester, server);
      expect(find.text('36, on 1 mat'), findsOneWidget);

      await operate(tester, 'Block');
      await tapText(tester, 'Block');
      expect(find.textContaining('Blocked since Dec 29, 2026.'), findsOne);
      expect(find.text('Block'), findsNothing);

      await operate(tester, 'Unblock');
      await tapText(tester, 'Unblock');
      expect(find.textContaining('Blocked since'), findsNothing);
      expect(server.calls, ['block: Un aviso', 'unblock: Un aviso']);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'deletes the event typing its name and restores it on $device',
      (tester) async {
        useSize(tester, size);
        final server = _Server();
        await open(tester, server);

        await operate(tester, 'Delete the event');
        expect(confirm(tester, 'Delete the event').onPressed, isNull);
        await tester.enterText(field('Type "Trofeo" to confirm'), 'Trofeo');
        await tester.pump();
        await tapText(tester, 'Delete the event');

        expect(
          find.textContaining('It goes for good on Jan 28, 2027.'),
          findsOne,
        );
        // Nothing of it can be touched until it is restored.
        for (final gone in [
          'Block',
          'Correct its data',
          'Force finish',
          'Mats',
        ]) {
          expect(find.text(gone), findsNothing, reason: gone);
        }
        await tester.tap(find.byTooltip('Back to the events'));
        await tester.pumpAndSettle();
        expect(find.text('Deleted for good on Jan 28, 2027'), findsOneWidget);
        await tester.tap(find.text('Trofeo'));
        await tester.pumpAndSettle();

        await operate(tester, 'Restore the event');
        await tapText(tester, 'Restore the event');
        expect(server.calls, ['delete: Un aviso', 'restore: Un aviso']);
        expect(find.text('Block'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('gives a whole league to another club on $device', (
      tester,
    ) async {
      useSize(tester, size);
      final server = _Server(
        hold: const EventHold(
          ownerAccountId: 'c0',
          league: 'Liga Yoseikan',
          dateLocked: true,
        ),
      );
      await open(tester, server);

      await tapText(tester, 'Correct its data');
      await tester.enterText(field('Reason'), 'Cambio de club');
      await tester.pump();
      // Nothing changed yet; and with groups the date stays.
      expect(confirm(tester, 'Save changes').onPressed, isNull);
      expect(
        tester
            .widget<ButtonStyleButton>(
              find.ancestor(
                of: find.descendant(
                  of: find.byType(AlertDialog),
                  matching: find.text('Dec 20, 2026'),
                ),
                matching: find.bySubtype<ButtonStyleButton>(),
              ),
            )
            .onPressed,
        isNull,
      );

      await tapText(tester, 'Change account');
      expect(confirm(tester, 'Save changes').onPressed, isNull);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byWidgetPredicate(
            (w) => w is TextField && w.decoration?.prefixIcon != null,
          ),
        ),
        'club1',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.widgetWithText(ListTile, 'club1'));
      await tester.tap(find.widgetWithText(ListTile, 'club1'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Every phase of Liga Yoseikan goes to club1'),
        findsOneWidget,
      );
      await tapText(tester, 'Save changes');

      expect(server.changed, (
        name: 'Trofeo',
        date: DateTime(2026, 12, 20),
        ownerAccountId: 'c1',
        reason: 'Cambio de club',
      ));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('says why a refused operation did nothing', (tester) async {
    useSize(tester, screenSizes['phone']!);
    final server = _Server(
      hold: EventHold(ownerAccountId: 'c0', deletesOn: DateTime(2027, 1, 28)),
    );
    await open(tester, server);

    server.error = dioError(409, data: {'code': 'PHASE_TAKEN'});
    await operate(tester, 'Restore the event');
    await tapText(tester, 'Restore the event');
    expect(find.textContaining('It was not restored.'), findsOneWidget);
    expect(find.textContaining('already has another phase'), findsOneWidget);

    server.error = networkError();
    await operate(tester, 'Restore the event');
    await tapText(tester, 'Restore the event');
    expect(find.textContaining('already has another phase'), findsNothing);
    expect(find.textContaining('It was not restored.'), findsOneWidget);
  });

  test('reads what the server says of an event', () {
    final hold = EventHold.fromJson({
      'ownerAccountId': 'c1',
      'league': null,
      'dateLocked': true,
      'blockedAt': '2026-12-29T10:00:00Z',
      'deletesOn': '2027-01-28',
    });
    expect(hold.blocked, isTrue);
    expect(hold.deletesOn, DateTime(2027, 1, 28));
    expect(EventPhase.fromWire('FINISHED'), EventPhase.finished);
  });
}
