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
    });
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
}
