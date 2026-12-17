import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, child: child)),
  ),
);

void main() {
  testWidgets('slide to pay confirms only when dragged to the end', (t) async {
    var paid = 0;
    await t.pumpWidget(_host(SlideToConfirm(label: 'Slide to pay AED 79', onConfirmed: () => paid++)));
    final knob = find.byType(GestureDetector).last;

    await t.drag(knob, const Offset(120, 0));
    await t.pump(const Duration(milliseconds: 500));
    expect(paid, 0, reason: 'a short drag springs back');

    await t.drag(knob, const Offset(400, 0));
    await t.pump(const Duration(milliseconds: 100));
    expect(paid, 1);
  });

  testWidgets('screen readers can confirm with a plain tap action', (t) async {
    var paid = 0;
    await t.pumpWidget(_host(SlideToConfirm(label: 'Slide to pay AED 79', onConfirmed: () => paid++)));
    final semantics = t.ensureSemantics();
    t.semantics.tap(find.semantics.byLabel('Slide to pay AED 79'));
    expect(paid, 1);
    semantics.dispose();
  });
}
