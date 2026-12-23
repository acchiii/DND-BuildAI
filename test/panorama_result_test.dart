import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dnd_build_ai/Views/client/panorama_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<Uint8List> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 2, 1),
    ui.Paint()..color = const ui.Color(0xFF336699),
  );
  final image = await recorder.endRecording().toImage(2, 1);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  testWidgets('panorama fullscreen opens and closes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PanoramaResultScreen(
          generatedImageBytes: await _testImage(),
          selectedDirection: 'Warm neutrals',
        ),
      ),
    );

    final fullscreenButton = find.byTooltip('Open fullscreen panorama');
    await tester.ensureVisible(fullscreenButton);
    await tester.tap(fullscreenButton);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Close fullscreen panorama'), findsOneWidget);

    await tester.tap(find.byTooltip('Close fullscreen panorama'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Open fullscreen panorama'), findsOneWidget);
  });
}
