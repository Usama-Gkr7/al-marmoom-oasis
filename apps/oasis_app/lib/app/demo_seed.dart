import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import '../core/providers/cart.dart';
import '../core/providers/providers.dart';
import '../core/providers/session.dart';

/// Fills the static backend with a signed-in guest, a balance and live orders,
/// for design reviews and screenshots. Enabled only with `--dart-define=DEMO_SEED=true`.
Future<void> seedDemo(ProviderContainer c) async {
  final session = c.read(sessionProvider.notifier);
  await session.sendCode('sara@example.com');
  await session.verify(CatalogFixtures.demoCode);
  await session.createProfile(fullName: 'Sara Al Mansoori', mobile: '50 123 4567');
  await c
      .read(walletRepositoryProvider)
      .topUp(amountFils: Money.aed(1300), method: PaymentMethod.card, idempotencyKey: 'demo-topup');
  final menu = await c.read(menuProvider.future);
  final acts = await c.read(activitiesProvider.future);
  final cart = c.read(cartProvider.notifier);
  // Two finished orders first, so Order history has rows to show.
  for (final ids in [
    ['ouzi'],
    ['burger', 'karak'],
  ]) {
    for (final id in ids) {
      cart.addItem(menu.firstWhere((m) => m.id == id));
    }
    for (final o in await cart.placeOrder()) {
      await c.read(kitchenRepositoryProvider).setStatus(o.id, OrderStatus.ready);
      await c.read(staffRepositoryProvider).setStatus(o.id, OrderStatus.served);
    }
  }
  cart.addItem(menu.firstWhere((m) => m.id == 'visit'), quantity: 2);
  // A few dishes in one order, so the order card shows its photo stack.
  for (final id in ['machboos', 'karak', 'pizza']) {
    cart.addItem(menu.firstWhere((m) => m.id == id));
  }
  final camel = acts.firstWhere((a) => a.id == 'camel');
  cart.addActivity(camel, camel.options.first);
  await cart.placeOrder();
  // Two more small live orders, so the Orders screen shows a busy day.
  for (final id in ['karak', 'coffee']) {
    cart.addItem(menu.firstWhere((m) => m.id == id));
    await cart.placeOrder();
  }
  cart.addItem(menu.firstWhere((m) => m.id == 'burger'));
  // `--dart-define=DEMO_ROLE=kitchen` shows the kitchen board.
  if (const String.fromEnvironment('DEMO_ROLE') == 'kitchen') {
    c.read(staticBackendProvider).changeRole(UserType.kitchen);
  }
  // `--dart-define=DEMO_ROLE=admin` shows the admin panel.
  if (const String.fromEnvironment('DEMO_ROLE') == 'admin') {
    c.read(staticBackendProvider).changeRole(UserType.admin);
  }
  // `--dart-define=DEMO_ROLE=staff` shows the staff app, as if an admin had changed the role.
  if (const String.fromEnvironment('DEMO_ROLE') == 'staff') {
    c.read(staticBackendProvider).changeRole(UserType.staff);
    final staff = c.read(staffRepositoryProvider);
    await staff.startShift(station: Station.cafe, openingFils: Money.aed(500));
    await staff.cashTopUp(guestId: 'demo-khalid', amountFils: Money.aed(200), idempotencyKey: 'demo-cash');
  }
}
