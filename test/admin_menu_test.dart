import 'package:dnd_build_ai/Views/admin/menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('admin workspace shows API status and section navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AdminMenuScreen(displayName: 'Maya Chen')),
    );

    expect(find.text('Welcome, Maya Chen.'), findsOneWidget);
    expect(find.text('Admin data is not connected'), findsOneWidget);

    await tester.tap(find.text('Inquiries').last);
    await tester.pumpAndSettle();

    expect(find.text('Inquiry management'), findsOneWidget);
    expect(find.text('No records loaded'), findsOneWidget);
  });
}
