import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import 'providers.dart';
import 'session.dart';

/// The signed-in staff member's open shift, or null. Refresh with `ref.invalidate` after an action.
final currentShiftProvider = FutureProvider<Shift?>((ref) {
  ref.watch(sessionProvider.select((s) => (s.profile?.id, s.profile?.userType)));
  return ref.watch(staffRepositoryProvider).currentShift();
});

/// Every order in progress plus today's served ones, live.
final staffOrdersProvider = StreamProvider<List<Order>>((ref) {
  ref.watch(sessionProvider.select((s) => (s.profile?.id, s.profile?.userType)));
  return ref.watch(staffRepositoryProvider).watchOrders();
});

/// What a scan of a guest's My QR found: the code (used up by the order) and who it belongs to.
typedef ScannedGuest = ({String code, GuestMatch guest});
