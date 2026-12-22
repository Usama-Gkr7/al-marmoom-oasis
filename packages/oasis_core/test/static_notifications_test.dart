import 'package:oasis_core/oasis_core.dart';
import 'package:test/test.dart';

void main() {
  test('the demo writes a notification when food is ready, and marking read clears the dot', () async {
    final b = StaticBackend(latency: Duration.zero);
    addTearDown(b.dispose);
    await b.wallet.topUp(amountFils: Money.aed(200), method: PaymentMethod.card, idempotencyKey: 'demo-key-1');
    final menu = await b.catalog.menu();
    final item = menu.firstWhere((m) => m.id == 'burger');
    final orders = await b.orders.placeOrder(
      lines: [OrderLine(itemId: item.id, name: item.name, unitPriceFils: item.priceFils, quantity: 1, art: item.art)],
      idempotencyKey: 'demo-order-1',
    );
    expect(await b.notifications.watch().first, isEmpty);
    await Future<void>.delayed(const Duration(seconds: 17));
    final notes = await b.notifications.watch().first;
    expect(notes.first.title, 'Your order ${orders.single.number} is ready');
    expect(notes.where((n) => !n.read), hasLength(2));
    await b.notifications.markAllRead();
    expect((await b.notifications.watch().first).every((n) => n.read), isTrue);
  }, timeout: const Timeout(Duration(seconds: 30)));
}
