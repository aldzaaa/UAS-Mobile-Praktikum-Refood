import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:refood/app/core/di.dart';
import 'package:refood/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await initDependencies();
  });

  testWidgets('app renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ReFoodApp());

    expect(find.text('ReFood'), findsOneWidget);
    expect(find.text('Good Food, Better Price, Less Waste'), findsOneWidget);
    expect(find.text('Makan enak. Kurangi sisa.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke ReFood'), findsOneWidget);
  });
}
