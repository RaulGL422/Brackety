import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/match/data/offline_op.dart';
import 'package:brackety/features/offline/data/offline_ops_csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'the rescue file keeps every column and is signed with the account key',
    () {
      final at = DateTime.utc(2027, 3, 10, 9);
      final csv = offlineOpsCsv(
        [
          OfflineOp(
            opId: 'op1',
            matchId: 'm1',
            action: MatchAction.warning,
            side: Side.blue,
            reason: 'Agarre; sin soltar',
            at: at,
            knownEvents: 2,
            account: 'a1',
          ),
          OfflineOp(
            opId: 'op2',
            matchId: 'm1',
            action: MatchAction.clockAdjust,
            delta: const Duration(seconds: -10),
            at: at,
            knownEvents: 3,
            account: 'a1',
          ),
        ],
        account: 'a1',
        key: '00112233445566778899aabbccddeeff',
      );

      // The signature, worked out apart (Python's hmac) over the lines below.
      expect(csv.split('\r\n'), [
        '﻿brackety-offline-ops;4;a1;6ed4db30d6f63b3104eb5c43a1737c1f89a72815f514c99ea58ecfb210dacce5',
        'opId;matchId;type;side;reason;at;knownEvents;actor;deltaMs;points',
        'op1;m1;WARNING;BLUE;"Agarre; sin soltar";2027-03-10T09:00:00.000Z;2;a1;;1',
        'op2;m1;CLOCK_ADJUST;;;2027-03-10T09:00:00.000Z;3;a1;-10000;1',
        '',
      ]);
    },
  );
}
