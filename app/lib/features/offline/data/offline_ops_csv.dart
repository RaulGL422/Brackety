import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../match/data/match_view.dart';
import '../../match/data/offline_op.dart';

/// The actions of [account] its device could not send, as a file the club imports (docs/modulos/
/// offline.md, "Rescate"). Read by the server's `OfflineOpsCsv`: same header, version and columns.
/// Signed with the account's [key] (docs/producto/panel-club-rediseno.md, 5): an edited file is refused.
String offlineOpsCsv(
  List<OfflineOp> ops, {
  required String account,
  required String key,
}) {
  final lines = [
    'opId;matchId;type;side;reason;at;knownEvents;actor;deltaMs;points',
    for (final op in ops)
      [
        op.opId,
        op.matchId,
        op.action.wire,
        sideToJson(op.side) ?? '',
        op.reason ?? '',
        op.at.toUtc().toIso8601String(),
        op.knownEvents,
        account,
        op.delta?.inMilliseconds ?? '',
        op.points,
      ].map((cell) => _cell('$cell')).join(';'),
  ];
  // CRLF as spreadsheets expect.
  final body = '${lines.join('\r\n')}\r\n';
  final signature = Hmac(sha256, _hex(key)).convert(utf8.encode(body));
  // A BOM so a spreadsheet opens accents right.
  return '\uFEFFbrackety-offline-ops;4;$account;$signature\r\n$body';
}

List<int> _hex(String hex) => [
  for (var i = 0; i + 1 < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
];

String _cell(String text) => text.contains(RegExp('[;"\r\n]'))
    ? '"${text.replaceAll('"', '""')}"'
    : text;
