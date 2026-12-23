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

  /// Fils from what an admin typed in AED ("12", "12.5", "1,200.75"), or null when it is not a
  /// price of 0 or more with at most 2 decimals. Parsed as text, never through a double.
  static int? parse(String text) {
    final m = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch(text.trim().replaceAll(',', ''));
    if (m == null) return null;
    return int.parse(m[1]!) * 100 + int.parse((m[2] ?? '0').padRight(2, '0'));
  }

  /// "12.50" for 1250 fils, "12" for 1200: the value an edit field starts with.
  static String plain(int fils) =>
      fils % 100 == 0 ? '${fils ~/ 100}' : '${fils ~/ 100}.${(fils % 100).toString().padLeft(2, '0')}';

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
