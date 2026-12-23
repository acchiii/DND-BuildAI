import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dnd_build_ai/Views/client/menu.dart';
import 'package:dnd_build_ai/Views/client/dimensions_prompt.dart';
import 'package:dnd_build_ai/Views/client/generating_visualization.dart';
import 'package:dnd_build_ai/Views/client/inquiry.dart';
import 'package:dnd_build_ai/Views/client/room_upload.dart';

void main() {
  testWidgets('inquiry photo action offers camera and gallery', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: InquiryScreen()));

    await tester.ensureVisible(find.text('+ Choose an image'));
    await tester.tap(find.text('+ Choose an image'));
    await tester.pumpAndSettle();

    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
  });

  testWidgets('design upload starts empty and requires a real room photo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoomUploadScreen()));

    expect(find.text('No photo selected'), findsOneWidget);
    expect(find.text('rivera-living-room.jpg'), findsNothing);

    await tester.tap(find.text('Continue to room details'));
    await tester.pumpAndSettle();

    expect(find.text('Choose or capture a room photo first.'), findsOneWidget);
  });

  testWidgets('selected design direction updates the active selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DimensionsPromptScreen()));

    expect(find.text('Selected direction: Modern minimalist'), findsOneWidget);
    await tester.ensureVisible(find.text('Warm neutrals'));
    await tester.tap(find.text('Warm neutrals'));
    await tester.pump();

    expect(find.text('Selected direction: Warm neutrals'), findsOneWidget);
  });

  testWidgets('generation displays a missing-photo error', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: GeneratingVisualizationScreen()),
    );
    await tester.pump();

    expect(
      find.text('Select a room photo before generating a design.'),
      findsOneWidget,
    );
  });

  testWidgets('dashboard greeting displays the signed-in user name', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuScreen(displayName: 'Maya Chen')),
    );

    expect(find.text('Good morning, Maya Chen.'), findsOneWidget);
  });

  testWidgets(
    'dashboard header stays fixed and submit inquiry opens a fixed-header form',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: MenuScreen()));

      expect(find.text('CLIENT WORKSPACE'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(find.text('CLIENT WORKSPACE'), findsOneWidget);

      final submitInquiry = find.text('Submit Inquiry');
      await tester.ensureVisible(submitInquiry);
      await tester.tap(submitInquiry);
      await tester.pumpAndSettle();

      expect(find.text("Let's talk about your space"), findsOneWidget);
      expect(find.text('+ Choose an image'), findsOneWidget);
      expect(find.text('living-room-reference.jpg'), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField).last).maxLines, 6);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -700),
      );
      await tester.pumpAndSettle();

      expect(find.text("Let's talk about your space"), findsOneWidget);

      final submit = find.text('Submit inquiry');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Inquiry details'), findsOneWidget);
      expect(find.text('Living room finish revision'), findsOneWidget);
      expect(find.text('Mabolo, Pangda-it, Cebu City'), findsOneWidget);
    },
  );

  testWidgets('client tabs and estimate-to-contract flow are connected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MenuScreen()));

    await tester.tap(find.text('Design'));
    await tester.pumpAndSettle();
    expect(find.text('Start with your room'), findsOneWidget);

    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(find.text('Project overview'), findsOneWidget);

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final estimates = find.text('My Estimates & Quotations');
    await tester.ensureVisible(estimates);
    await tester.tap(estimates);
    await tester.pumpAndSettle();

    expect(find.text('Estimate & quotation'), findsOneWidget);
    await tester.tap(find.text('Accept quotation'));
    await tester.pumpAndSettle();
    expect(find.text('Contract'), findsOneWidget);

    await tester.tap(find.text('Accept sample terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View project progress'));
    await tester.pumpAndSettle();
    expect(find.text('Project overview'), findsOneWidget);

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('notifications open their related client views', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MenuScreen()));

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your inquiry is being reviewed'));
    await tester.pumpAndSettle();

    expect(find.text('Inquiry details'), findsOneWidget);
    expect(
      find.text(
        "I'd like a warm, minimalist finish for our living room. "
        'Please explore oak flooring, neutral walls and warm lighting '
        'without changing the room structure.',
      ),
      findsOneWidget,
    );
  });
}
