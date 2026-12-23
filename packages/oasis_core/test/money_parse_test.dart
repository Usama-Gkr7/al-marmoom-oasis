import 'package:oasis_core/oasis_core.dart';
import 'package:test/test.dart';

void main() {
  test('admin prices are read in AED without rounding errors', () {
    expect(Money.parse('12'), 1200);
    expect(Money.parse('12.5'), 1250);
    expect(Money.parse(' 1,200.75 '), 120075);
    expect(Money.parse('0.10'), 10);
    expect(Money.parse('4.76'), 476);
  });

  test('anything that is not a price is refused', () {
    for (final bad in ['', '-5', '1.234', 'abc', '12.', '.5', '1e3']) {
      expect(Money.parse(bad), isNull, reason: bad);
    }
  });

  test('a price shows back as the admin would type it', () {
    expect(Money.plain(1250), '12.50');
    expect(Money.plain(1200), '12');
    expect(Money.parse(Money.plain(476)), 476);
  });
}
