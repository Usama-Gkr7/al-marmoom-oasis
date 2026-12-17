/// Money is stored as integer fils (1 AED = 100 fils), never as a double.
abstract final class Money {
  static int aed(num amount) => (amount * 100).round();

  /// `AED 79`, `AED 4.76`, `-AED 12`.
  static String format(int fils) {
    final sign = fils < 0 ? '-' : '';
    final abs = fils.abs();
    final whole = group(abs ~/ 100);
    final cents = abs % 100;
    return cents == 0 ? '${sign}AED $whole' : '${sign}AED $whole.${cents.toString().padLeft(2, '0')}';
  }

  /// The 5% VAT already included in a VAT-inclusive [totalFils].
  static int vatIncluded(int totalFils) => (totalFils * 5 / 105).round();

  /// `1,840`: a whole number with thousands separators (points, counts).
  static String group(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}
