import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:refood/app/shared/widgets.dart';
import 'package:refood/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Pembeli memesan dan penjual memproses lewat API', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await app.main();

    const testServer = String.fromEnvironment('REFOOD_TEST_SERVER');
    if (testServer.isNotEmpty) {
      await _tap(tester, find.text('Alamat server'));
      final serverField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(serverField, testServer);
      await _tap(tester, find.widgetWithText(FilledButton, 'Simpan'));
      await _waitFor(tester, find.text('Masuk ke ReFood').hitTestable());
    }

    await _login(tester, 'customer@refood.com');
    final search = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Cari makanan...',
    );
    await _waitFor(tester, search);
    await tester.enterText(search, 'Croissant');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _tap(
      tester,
      find
          .descendant(
            of: find.byType(FoodCard),
            matching: find.text('Croissant'),
          )
          .hitTestable(),
    );
    await _tap(tester, find.text('Pesan Sekarang'));
    await _tap(tester, find.text('Konfirmasi Pesanan'));

    await _tap(tester, _tab('Pesanan'));
    await _waitFor(tester, find.text('Pesanan Saya'));
    final orderCode = find.textContaining('Kode: RF-').first;
    await _waitFor(tester, orderCode);
    final code = tester.widget<Text>(orderCode).data!.split('Kode: ').last;
    final orderRow = find.ancestor(
      of: find.textContaining(code),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: orderRow, matching: find.text('pending')),
      findsOneWidget,
    );

    await _tap(tester, _tab('Profil'));
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Edit Profil'));
    final profileName = find
        .descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        )
        .first;
    await tester.enterText(profileName, 'Pembeli ReFood');
    await _tap(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await _waitFor(
      tester,
      find.widgetWithText(ListTile, 'Pembeli ReFood').hitTestable(),
    );
    await _tap(tester, find.text('Logout'));
    await _login(tester, 'seller@refood.com');
    await _tap(tester, _tab('Pesanan'));
    await _waitFor(tester, find.text('Pesanan Masuk'));

    await _tap(
      tester,
      find.descendant(of: orderRow, matching: find.text('Konfirmasi')),
    );
    await _tap(
      tester,
      find.descendant(of: orderRow, matching: find.text('Batalkan')),
    );
    await _waitFor(
      tester,
      find.descendant(of: orderRow, matching: find.text('cancelled')),
    );
    await _tap(tester, _tab('Profil'));
    await _tap(tester, find.text('Logout'));
    await _waitFor(tester, find.text('Masuk ke ReFood'));
  });
}

Finder _tab(String name) => find.widgetWithText(NavigationDestination, name);

Future<void> _login(WidgetTester tester, String email) async {
  await _waitFor(tester, find.text('Masuk ke ReFood'));
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), '12345678');
  await _tap(tester, find.text('Login'));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 20));
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
  await tester.pump(const Duration(milliseconds: 350));
}
