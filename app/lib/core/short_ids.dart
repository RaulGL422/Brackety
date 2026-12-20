import 'dart:convert';

final _uuid = RegExp(
  '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}',
);

/// [path] with each id in 22 characters instead of 36, so an address can be read (Raul,
/// 2026-12-14). The same 16 bytes, in base64url.
String shortPath(String path) =>
    path.replaceAllMapped(_uuid, (m) => shortId(m[0]!));

String shortId(String uuid) {
  final hex = uuid.replaceAll('-', '');
  final bytes = [
    for (var i = 0; i < 32; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];
  return base64Url.encode(bytes).replaceAll('=', '');
}

/// The full id of a route's [value], short or long; anything else as it came.
String longId(String value) {
  if (value.length != 22) return value;
  final List<int> bytes;
  try {
    bytes = base64Url.decode('$value==');
  } on FormatException {
    return value;
  }
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')]
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// [longId] for an address part that may carry a word first, like `edit-` or `qr-`.
String? longPart(String? part) {
  if (part == null) return null;
  final prefixed = RegExp(r'^([a-z]+-)(.{22})$').firstMatch(part);
  return prefixed == null ? longId(part) : prefixed[1]! + longId(prefixed[2]!);
}
