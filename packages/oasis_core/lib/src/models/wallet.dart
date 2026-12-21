enum LedgerKind { card, cash, order, bonus, refund }

/// One change to the wallet balance. The ledger is append-only.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.title,
    required this.detail,
    required this.amountFils,
    required this.kind,
    required this.at,
  });

  final String id;
  final String title;
  final String detail;

  /// Positive for money in, negative for money out.
  final int amountFils;
  final LedgerKind kind;
  final DateTime at;
}

/// Balance and points, derived from the ledgers.
class WalletSummary {
  const WalletSummary({required this.balanceFils, required this.points, required this.ledger});

  static const empty = WalletSummary(balanceFils: 0, points: 0, ledger: []);

  final int balanceFils;
  final int points;
  final List<LedgerEntry> ledger;
}

/// A top-up package shown on the top-up screen.
class TopUpPackage {
  const TopUpPackage({required this.amountFils, required this.title, required this.subtitle});
  final int amountFils;
  final String title;
  final String subtitle;
}

enum PaymentMethod {
  card('Card', 'Visa, Mastercard · via Stripe'),
  applePay('Apple Pay', 'Fast checkout'),
  googlePay('Google Pay', 'Fast checkout'),
  cash('Cash at the counter', 'Show your QR to staff');

  const PaymentMethod(this.label, this.detail);
  final String label;
  final String detail;
}
