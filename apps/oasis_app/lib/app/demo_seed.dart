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
      .topUp(amountFils: Money.aed(600), method: PaymentMethod.card, idempotencyKey: 'demo-topup');
  final menu = await c.read(menuProvider.future);
  final acts = await c.read(activitiesProvider.future);
  final cart = c.read(cartProvider.notifier);
  cart.addItem(menu.firstWhere((m) => m.id == 'visit'), quantity: 2);
  final camel = acts.firstWhere((a) => a.id == 'camel');
  cart.addActivity(camel, camel.options.first);
  await cart.placeOrder();
  cart.addItem(menu.firstWhere((m) => m.id == 'burger'));
}
