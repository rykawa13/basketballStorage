import 'package:flutter_test/flutter_test.dart';
import 'package:basketball_inventory/main.dart';
import 'package:basketball_inventory/database/database_helper.dart';

void main() {
  testWidgets('App should start without errors', (WidgetTester tester) async {
    final databaseHelper = DatabaseHelper();
    await databaseHelper.initDatabase();

    await tester.pumpWidget(
      BasketballInventoryApp(
        databaseHelper: databaseHelper,
      ),
    );

    // Проверяем, что приложение запускается
    expect(find.byType(BasketballInventoryApp), findsOneWidget);
  });
}