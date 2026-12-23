import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/core/data/supabase_backend.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('a menu row becomes a menu item', () {
    final item = menuItemFromRow({
      'id': 'luqaimat',
      'name': 'Luqaimat',
      'price_fils': 2500,
      'category': 'bites',
      'description': 'Golden dumplings',
      'art': 'luqaimat',
      'photo': null,
      'unit_label': 'Per plate',
      'tags': ['Emirati'],
      'sample_price': false,
      'choices': ['Plain', 'With honey'],
    });
    expect(item.choices, ['Plain', 'With honey']);
    expect(item.priceFils, 2500);
    expect(item.category, MenuCategory.bites);
    expect(item.tags, ['Emirati']);
  });

  test('an activity row keeps its options in order, and one without options is hidden', () {
    final horse = activityFromRow({
      'id': 'horse',
      'name': 'Horse riding',
      'kind': 'ride',
      'activity_options': [
        {'minutes': 30, 'price_fils': 11000},
        {'minutes': 15, 'price_fils': 6000},
      ],
    });
    expect(horse!.options.map((o) => o.minutes), [15, 30]);
    expect(horse.fromPriceFils, 6000);
    expect(activityFromRow({'id': 'x', 'name': 'X', 'kind': 'tour', 'activity_options': []}), isNull);
  });

  test('a payment line adds own money and bonus', () {
    final e = ledgerEntryFromRow({
      'id': 7,
      'kind': 'order_payment',
      'paid_fils': -1000,
      'bonus_fils': -2000,
      'reference': 'Order A1',
      'created_at': '2026-12-21T07:40:00Z',
    });
    expect(e.amountFils, -3000);
    expect(e.kind, LedgerKind.order);
    expect(e.detail, 'Order A1');
  });

  test('server money errors become the matching failures', () {
    final short = appFailureFrom(
      const PostgrestException(
        message: 'INSUFFICIENT_BALANCE',
        code: 'PT409',
        details: '{"balance_fils": 4000, "amount_fils": 4500, "missing_fils": 500}',
        hint: 'Not enough balance.',
      ),
    );
    expect(short, isA<InsufficientBalanceFailure>());
    expect((short as InsufficientBalanceFailure).shortByFils, 500);
    expect(
      appFailureFrom(const PostgrestException(message: 'WALLET_LIMIT_EXCEEDED', code: 'PT409')),
      isA<WalletLimitFailure>(),
    );
    expect(appFailureFrom(const PostgrestException(message: 'denied', code: '42501')), isA<AuthFailure>());
    expect(
      appFailureFrom(const AuthException('expired', statusCode: '403', code: 'otp_expired')),
      isA<ValidationFailure>(),
    );
    expect(appFailureFrom(Exception('ClientException: Failed to fetch')), isA<NetworkFailure>());
  });

  test('an order sends items and quantities only, never prices', () {
    final json = orderLinesJson(const [
      OrderLine(itemId: 'burger', name: 'Burger', unitPriceFils: 1, quantity: 2, art: ''),
      OrderLine(itemId: 'horse', name: 'Horse · 30 min', unitPriceFils: 1, quantity: 1, art: '', minutes: 30),
      OrderLine(itemId: 'burger', name: 'Burger', unitPriceFils: 1, quantity: 1, art: '', note: 'Hot'),
    ]);
    expect(json, [
      {'item_id': 'burger', 'quantity': 2},
      {'item_id': 'horse', 'quantity': 1, 'minutes': 30},
      {'item_id': 'burger', 'quantity': 1, 'note': 'Hot'},
    ]);
  });

  test('a server order becomes an order with its lines', () {
    final o = orderFromRow({
      'id': 'b5c0',
      'number': 'R102',
      'type': 'activity',
      'status': 'paid',
      'total_fils': 11000,
      'points': 110,
      'station': 'Stables',
      'queue_position': 2,
      'created_at': '2026-12-21T12:00:00Z',
      'order_items': [
        {
          'item_id': 'horse',
          'name': 'Horse riding · 30 min',
          'unit_price_fils': 11000,
          'quantity': 1,
          'minutes': 30,
          'art': 'horse',
          'photo': null,
          'unit_name': 'rider',
          'note': null,
        },
      ],
    });
    expect(o.lines.single.note, isNull);
    expect(o.type, OrderType.activity);
    expect(o.totalFils, 11000);
    expect(o.queuePosition, 2);
    expect(o.lines.single.minutes, 30);
  });

  test('a test top-up line says no card was charged', () {
    final e = ledgerEntryFromRow({
      'id': 9,
      'kind': 'test_top_up',
      'paid_fils': 10000,
      'bonus_fils': 0,
      'reference': 'Test top-up (no card)',
      'created_at': '2026-12-21T12:00:00Z',
    });
    expect((e.title, e.detail, e.amountFils), ('Test top-up', 'No card charged', 10000));
  });

  test('ordering errors from the server become clear messages', () {
    final sold = appFailureFrom(
      const PostgrestException(message: 'SOLD_OUT', code: 'PT409', details: '{"item_id":"pizza","name":"Pizza"}'),
    );
    expect(sold, isA<SoldOutFailure>());
    expect(sold.message, contains('Pizza'));
    expect(
      appFailureFrom(const PostgrestException(message: 'TEST_TOP_UPS_OFF', code: 'PT409', hint: 'Off.')),
      isA<NotAvailableYetFailure>(),
    );
    expect(
      appFailureFrom(const PostgrestException(message: 'NOT_FOUND', code: 'PT404', hint: 'Gone.')).message,
      'Gone.',
    );
  });

  test('a server notification becomes a notification, read or unread', () {
    final n = notificationFromRow({
      'id': 12,
      'kind': 'ticket',
      'title': 'Ticket R106 is ready',
      'body': 'Please go to Stables.',
      'data': {'order_id': 'b5c0', 'number': 'R106', 'status': 'ready'},
      'read_at': null,
      'created_at': '2026-12-22T08:00:00Z',
    });
    expect((n.id, n.kind, n.orderId, n.read), ('12', NotificationKind.ticket, 'b5c0', false));
    expect(
      notificationFromRow({
        ...{
          'id': 1,
          'kind': 'wallet',
          'title': 't',
          'body': null,
          'data': {},
          'read_at': '2026-12-22T08:01:00Z',
          'created_at': '2026-12-22T08:00:00Z',
        },
      }).read,
      true,
    );
  });

  test('notification switches default to on when a value is missing', () {
    final s = settingsFromRow({'notify_orders': false, 'notify_rides': null});
    expect((s.orders, s.rides, s.offers), (false, true, true));
  });

  test('a cancelled server order reads as cancelled, with its reason', () {
    final o = orderFromRow({
      'id': 'c1',
      'number': 'A122',
      'type': 'food',
      'status': 'cancelled',
      'total_fils': 15300,
      'points': 153,
      'created_at': '2026-12-23T09:45:00Z',
      'payment': 'wallet',
      'cancel_reason': 'Kitchen problem',
      'order_items': const [],
    });
    expect(o.status, OrderStatus.cancelled);
    expect(o.status.isActive, isFalse);
    expect(o.cancelReason, 'Kitchen problem');
  });
}
