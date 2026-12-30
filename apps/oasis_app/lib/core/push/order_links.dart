import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Orders that a tapped notification points to: the live order card (from Android, over a
/// platform channel) and the "order ready" push (from Firebase). Only order ids pass; the order
/// screen itself checks the order is the guest's own.
final orderLinksProvider = Provider<OrderLinks>((ref) {
  final links = OrderLinks();
  ref.onDispose(links.dispose);
  return links;
});

final _uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

class OrderLinks {
  OrderLinks() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'open') open(call.arguments);
      });
    }
  }

  static const _channel = MethodChannel('ae.almarmoom.oasis/order_links');
  final _opened = StreamController<String>.broadcast();
  String? _pending;

  /// Orders to open now, while the guest app is on screen.
  Stream<String> get opened => _opened.stream;

  /// Opens [id] when it is an order id; kept for later if the guest app is not on screen yet.
  void open(Object? id) {
    if (id is! String || !_uuid.hasMatch(id)) return;
    if (_opened.hasListener) {
      _opened.add(id);
    } else {
      _pending = id;
    }
  }

  /// The order a notification tap asked for before the guest app was ready, once.
  Future<String?> takePending() async {
    final kept = _pending;
    _pending = null;
    if (kept != null) return kept;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final id = await _channel.invokeMethod<String>('takePending');
      return id != null && _uuid.hasMatch(id) ? id : null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  void dispose() => _opened.close();
}

/// Sits around the guest tabs and opens an order's details when a notification asks for it.
class OrderLinkListener extends ConsumerStatefulWidget {
  const OrderLinkListener({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<OrderLinkListener> createState() => _OrderLinkListenerState();
}

class _OrderLinkListenerState extends ConsumerState<OrderLinkListener> {
  StreamSubscription<String>? _sub;

  @override
  void initState() {
    super.initState();
    final links = ref.read(orderLinksProvider);
    _sub = links.opened.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final id = await links.takePending();
      if (id != null) _open(id);
    });
  }

  void _open(String id) {
    if (mounted) GoRouter.of(context).push('/order/$id');
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
