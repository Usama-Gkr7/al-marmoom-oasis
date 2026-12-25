import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../providers/providers.dart';

/// Shows a banner at the top of the guest's screen the moment a notification arrives (an order is
/// ready, a ticket is called, cash was added), wherever they are in the app. It also stays in the
/// notifications list. Tapping the banner opens the order or the list.
class NotificationBanners extends ConsumerStatefulWidget {
  const NotificationBanners({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<NotificationBanners> createState() => _NotificationBannersState();
}

class _NotificationBannersState extends ConsumerState<NotificationBanners> {
  // Null until the first list loads: what is already there is not news.
  Set<String>? _seen;

  void _onList(List<AppNotification> list) {
    final seen = _seen;
    _seen = {...?seen, for (final n in list) n.id};
    if (seen == null) return;
    for (final n in freshArrivals(seen, list, DateTime.now())) {
      _show(n);
    }
  }

  void _show(AppNotification n) {
    // This widget wraps the guest tabs, which stay mounted under any screen pushed on top, so its
    // context reaches the app's top overlay wherever the guest is.
    if (!mounted) return;
    // Food or a ride ready is the moment the guest is waiting for: a firm tap; anything else, a light one.
    final callsGuest = n.kind == NotificationKind.order || n.kind == NotificationKind.ticket;
    callsGuest ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
    final orderId = n.orderId;
    showOasisToast(
      context,
      title: n.title,
      message: n.body.isEmpty ? null : n.body,
      icon: switch (n.kind) {
        NotificationKind.ticket => Icons.confirmation_number_outlined,
        NotificationKind.wallet => Icons.account_balance_wallet_outlined,
        NotificationKind.offer => Icons.local_offer_outlined,
        NotificationKind.order => Icons.restaurant_rounded,
      },
      duration: const Duration(seconds: 6),
      onTap: () => GoRouter.of(context).push(orderId == null ? '/notifications' : '/order/$orderId'),
    );
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(notificationsProvider, (_, next) {
      if (next.value case final list?) _onList(list);
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
