import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import 'providers.dart';

/// Every order in progress plus today's served ones, live; the admin's money views refresh with it.
final adminLiveOrdersProvider = StreamProvider<List<Order>>(
  (ref) => ref.watch(kitchenRepositoryProvider).watchOrders(),
);

final adminUsersProvider = FutureProvider.autoDispose.family<List<AdminUser>, String>(
  (ref, query) => ref.watch(adminRepositoryProvider).findUsers(query),
);

final adminUserProvider = FutureProvider.autoDispose.family<AdminUserDetail, String>(
  (ref, id) => ref.watch(adminRepositoryProvider).user(id),
);

/// One day of money; reloads whenever an order changes, and every minute for top-ups and shifts.
final adminDayReportProvider = FutureProvider.autoDispose.family<DayReport, DateTime>((ref, day) {
  ref.watch(adminLiveOrdersProvider);
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(adminRepositoryProvider).dayReport(day);
});

/// Analytics for a range of days (both included); reloads with orders, and every minute.
final adminRangeReportProvider = FutureProvider.autoDispose.family<RangeReport, ({DateTime from, DateTime to})>((
  ref,
  range,
) {
  ref.watch(adminLiveOrdersProvider);
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(adminRepositoryProvider).rangeReport(range.from, range.to);
});

final adminDishesProvider = FutureProvider.autoDispose<List<AdminDish>>((ref) {
  ref.watch(catalogVersionProvider);
  return ref.watch(adminRepositoryProvider).dishes();
});

final adminActivitiesProvider = FutureProvider.autoDispose<List<AdminActivity>>((ref) {
  ref.watch(catalogVersionProvider);
  return ref.watch(adminRepositoryProvider).activities();
});

final adminPromosProvider = FutureProvider.autoDispose<List<AdminPromo>>((ref) {
  ref.watch(catalogVersionProvider);
  return ref.watch(adminRepositoryProvider).promos();
});

final adminSettingsProvider = FutureProvider.autoDispose<List<AppSetting>>(
  (ref) => ref.watch(adminRepositoryProvider).settings(),
);
