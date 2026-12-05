import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/shape.dart';

const _rect = Rect.fromLTWH(0, 0, 320, 48);

Symbol _fill(ShapeBorder shape) {
  final canvas = TestRecordingCanvas();
  shape.paintInterior(canvas, _rect, Paint(), textDirection: TextDirection.ltr);
  return canvas.invocations.single.invocation.memberName;
}

void main() {
  test('uneven corners fill as a path', () {
    expect(_fill(AppShape.vertical(bottom: AppCorner.lg)), #drawPath);
    expect(_fill(AppShape.top(AppCorner.lg)), #drawPath);
  });

  test('even corners fill as a superellipse or a rect', () {
    final even = AppShape.of(AppRadius.all(AppCorner.lg));
    expect(_fill(even), #drawRSuperellipse);
    expect(_fill(AppShape.vertical()), #drawRect);
  });

  test('lerping, scaling and copying keep uneven corners a path', () {
    final bottom = AppShape.vertical(bottom: AppCorner.lg);
    final top = AppShape.top(AppCorner.lg);
    expect(_fill(ShapeBorder.lerp(bottom, top, 0.25)!), #drawPath);
    expect(_fill(bottom.scale(2)), #drawPath);
    expect(_fill(bottom.copyWith(side: const BorderSide())), #drawPath);
  });
}
