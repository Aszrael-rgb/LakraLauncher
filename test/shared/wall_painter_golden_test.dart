import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakra_launcher/shared/painters/wall_painter.dart';

/// Referencia visual de la pared de ladrillo. Si cambias el dibujo a
/// propósito, regenera la imagen con `flutter test --update-goldens`.
void main() {
  testWidgets('brick wall matches its visual reference', (tester) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: SizedBox.expand(child: CustomPaint(painter: WallPainter())),
        ),
      ),
    );

    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/brick_wall.png'),
    );
  });
}
