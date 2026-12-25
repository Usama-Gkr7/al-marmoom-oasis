import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/oasis_photo.dart';
import '../../../core/widgets/page.dart';

/// The bell: order, ticket and wallet messages, newest first. Opening it marks them read.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Unread ones keep their dot for this visit; the badge clears at once.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_markRead()));
  }

  Future<void> _markRead() async {
    try {
      await ref.read(notificationRepositoryProvider).markAllRead();
    } on AppFailure catch (e) {
      debugPrint('Mark read failed: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(notificationsProvider);
    final list = async.value ?? const <AppNotification>[];
    return OasisPage(
      title: 'Notifications',
      showBack: true,
      children: [
        if (async.isLoading && list.isEmpty)
          const SkeletonRows()
        else if (async.hasError && list.isEmpty)
          ErrorView(message: friendlyMessage(async.error!), onRetry: () => ref.invalidate(notificationsProvider))
        else if (list.isEmpty)
          EmptyState(
            picture: const OasisPhoto(OasisPhoto.dusk, alignment: Alignment(0, 0.1)),
            icon: Icons.notifications_none_rounded,
            title: 'Nothing new for now',
            message: "We'll tell you here when your food or ride is ready",
            actionLabel: 'Explore the oasis',
            onAction: () => context.go('/explore'),
          )
        else
          GlassGroup(children: [for (final n in list) _NotificationRow(note: n)]),
      ],
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.note});
  final AppNotification note;

  IconData get _icon => switch (note.kind) {
    NotificationKind.order => Icons.restaurant_rounded,
    NotificationKind.ticket => Icons.confirmation_number_outlined,
    NotificationKind.wallet => Icons.account_balance_wallet_outlined,
    NotificationKind.offer => Icons.card_giftcard_rounded,
  };

  String _ago(DateTime at) {
    final d = DateTime.now().difference(at);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} h ago';
    return '${at.day}/${at.month}/${at.year}';
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Pressable(
      onTap: () => context.go(note.kind == NotificationKind.wallet ? '/profile' : '/orders'),
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PorcelainTile(icon: _icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.title, style: OasisText.title.copyWith(fontSize: 14)),
                  if (note.body.isNotEmpty) Text(note.body, style: OasisText.caption.copyWith(fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(_ago(note.createdAt), style: OasisText.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
            if (!note.read)
              Semantics(
                label: 'Unread',
                child: Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 6, left: 8),
                  decoration: BoxDecoration(color: OasisColors.accent, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
