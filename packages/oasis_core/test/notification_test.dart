import 'package:oasis_core/oasis_core.dart';
import 'package:test/test.dart';

AppNotification _n(String id, int minAgo, {bool read = false}) => AppNotification(
  id: id,
  kind: NotificationKind.ticket,
  title: id,
  body: '',
  createdAt: DateTime(2026, 12, 23, 12).subtract(Duration(minutes: minAgo)),
  read: read,
);

void main() {
  final at = DateTime(2026, 12, 23, 12);

  test('only new, unread and recent notifications get a banner, oldest first', () {
    final got = freshArrivals(
      {'seen'},
      [_n('b', 0), _n('seen', 0), _n('read', 0, read: true), _n('old', 30), _n('a', 1)],
      at,
    );
    expect(got.map((n) => n.id), ['a', 'b']);
  });

  test('nothing new means no banner', () => expect(freshArrivals({'a'}, [_n('a', 0)], at), isEmpty));
}
