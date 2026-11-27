// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chula_chalu_app/customer_dashboard.dart';
import 'package:chula_chalu_app/main.dart';
import 'package:chula_chalu_app/my_orders_page.dart';
import 'package:chula_chalu_app/order_details_page.dart';
import 'package:chula_chalu_app/services/order_service.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ChulaChaluApp());

    expect(find.text('Chula Chalu'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Restaurant Owner login has MaterialLocalizations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ChulaChaluApp());

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restaurant Owner'));
    await tester.pumpAndSettle();

    expect(find.text('Owner Login'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('My Orders button opens the orders page', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: CustomerDashboard()));

    final ordersButton = find.widgetWithText(TextButton, 'My Orders');
    expect(tester.widget<TextButton>(ordersButton).onPressed, isNotNull);

    await tester.tap(ordersButton);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.byType(MyOrdersPage), findsOneWidget);
  });

  testWidgets('Order card shows its details and opens the details page', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(home: MyOrdersPage(orderService: _FakeOrderService())),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Order ID: 42'), findsOneWidget);
    expect(find.text('Status: Delivered'), findsOneWidget);

    await tester.tap(find.text('Order ID: 42'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.byType(OrderDetailsPage), findsOneWidget);
  });
}

class _FakeOrderService extends OrderService {
  @override
  Future<List<dynamic>> getOrderHistory() async => [
    {
      'order_id': 42,
      'order_date': '2026-01-01',
      'status': 'Delivered',
      'payment_method': 'Card',
      'payment_status': 'Paid',
      'delivery_address': 'Test address',
      'total_amount': 25.0,
    },
  ];
}
