import 'package:brackety/core/short_ids.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const id = '3f2a9c1e-5b7d-4e21-9a0c-08b1d2e3f4a5';

  test('an id goes to 22 characters and back', () {
    final short = shortId(id);
    expect(short.length, 22);
    expect(longId(short), id);
  });

  test('a path keeps its words and shortens only its ids', () {
    expect(
      shortPath('/events/$id/categories/$id/teams'),
      '/events/${shortId(id)}/categories/${shortId(id)}/teams',
    );
  });

  test('an old long id, or anything that is not one, stays as it came', () {
    expect(longId(id), id);
    expect(longId('mat2'), 'mat2');
    expect(longId('participants-and-teams'), 'participants-and-teams');
  });

  test('a page part keeps its word and lengthens its id', () {
    expect(longPart('edit-${shortId(id)}'), 'edit-$id');
    expect(longPart('qr-${shortId(id)}'), 'qr-$id');
    expect(longPart(shortId(id)), id);
    expect(longPart('organizations'), 'organizations');
    expect(longPart(null), isNull);
  });
}
