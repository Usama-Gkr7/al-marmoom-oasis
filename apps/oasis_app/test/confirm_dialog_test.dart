import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

void main() {
  Future<bool?> open(WidgetTester t, String tap) async {
    bool? result;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => Center(
            child: TextButton(
              onPressed: () async => result = await showOasisConfirm(
                c,
                title: 'Log out?',
                message: 'You are signed in as a@b.com.',
                confirmLabel: 'Log out',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('You are signed in as a@b.com.'), findsOneWidget);
    await t.tap(find.text(tap));
    await t.pumpAndSettle();
    return result;
  }

  testWidgets('Stay keeps the user signed in', (t) async => expect(await open(t, 'Stay'), isFalse));
  testWidgets('Log out confirms', (t) async => expect(await open(t, 'Log out'), isTrue));
}
