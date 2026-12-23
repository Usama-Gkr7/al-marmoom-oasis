/// What a notification is about. Matches the `kind` column of `notifications`.
enum NotificationKind { order, ticket, wallet, offer }

/// One message in the guest's notifications list.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.orderId,
    this.read = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;

  /// The order or ticket it is about, if any.
  final String? orderId;
  final bool read;

  AppNotification markRead() =>
      AppNotification(id: id, kind: kind, title: title, body: body, createdAt: createdAt, orderId: orderId, read: true);
}

/// The guest's notification switches (Profile > Notifications), kept on the server.
class NotificationSettings {
  const NotificationSettings({this.orders = true, this.rides = true, this.offers = true});

  /// Food ready.
  final bool orders;

  /// Ride and henna tickets ready.
  final bool rides;

  /// Rewards and offers news.
  final bool offers;

  NotificationSettings copyWith({bool? orders, bool? rides, bool? offers}) =>
      NotificationSettings(orders: orders ?? this.orders, rides: rides ?? this.rides, offers: offers ?? this.offers);
}

/// Notifications that just arrived and deserve a banner: not seen before, unread and recent
/// (a list loaded after a long time away should not fire a stack of old banners). Oldest first.
List<AppNotification> freshArrivals(Set<String> seen, List<AppNotification> now, DateTime at) => [
  for (final n in now)
    if (!seen.contains(n.id) && !n.read && at.difference(n.createdAt) < const Duration(minutes: 5)) n,
]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
