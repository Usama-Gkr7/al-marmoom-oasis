import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

Widget _host(Widget child, {bool screenReader = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(accessibleNavigation: screenReader),
    child: Scaffold(
      body: Center(child: SizedBox(width: 320, child: child)),
    ),
  ),
);

void main() {
  testWidgets('hold to confirm fires only after a full hold; letting go early does nothing', (t) async {
    var fired = 0;
    await t.pumpWidget(_host(HoldToConfirm(label: 'Refund AED 50', onConfirmed: () => fired++)));

    final early = await t.startGesture(t.getCenter(find.text('Refund AED 50')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Keep holding'), findsOneWidget);
    await early.up();
    await t.pumpAndSettle();
    expect(fired, 0);

    final full = await t.startGesture(t.getCenter(find.text('Refund AED 50')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1300));
    await full.up();
    await t.pumpAndSettle();
    expect(fired, 1);
  });

  testWidgets('with a screen reader on, hold to confirm is an ordinary tap', (t) async {
    var fired = 0;
    await t.pumpWidget(_host(HoldToConfirm(label: 'Remove', onConfirmed: () => fired++), screenReader: true));
    await t.tap(find.text('Remove'));
    await t.pumpAndSettle();
    expect(fired, 1);
    expect(find.text('Double tap to confirm'), findsOneWidget);
  });

  testWidgets('a busy button turns into a ring, a done one into a tick, and neither can be tapped', (t) async {
    var taps = 0;
    await t.pumpWidget(_host(OasisButton(label: 'Pay AED 100', loading: true, onPressed: () => taps++)));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Pay AED 100, working'), findsOneWidget);
    await t.tap(find.byType(OasisButton), warnIfMissed: false);
    expect(taps, 0);

    await t.pumpWidget(_host(OasisButton(label: 'Pay AED 100', done: true, onPressed: () => taps++)));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('Pay AED 100, done'), findsOneWidget);
  });

  testWidgets('tabs still switch with the gliding underline', (t) async {
    var index = 0;
    await t.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) =>
              SegmentedTabs(labels: const ['Menu', 'Rides'], index: index, onChanged: (i) => set(() => index = i)),
        ),
      ),
    );
    await t.tap(find.text('Rides'));
    await t.pumpAndSettle();
    expect(index, 1);
  });
}
