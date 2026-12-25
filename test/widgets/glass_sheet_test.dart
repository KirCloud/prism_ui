import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

const _phone = Size(402, 874);

Future<void> _open(
  WidgetTester tester,
  Size size, {
  BorderRadius? display,
}) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  addTearDown(tester.view.reset);
  late BuildContext page;
  await tester.pumpWidget(
    HostApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).applyDisplayCornerRadii(display),
        child: ViewScope(
          size: size,
          isMobile: size.width < 600,
          child: LiquidGlassScope(
            enabled: true,
            quality: LiquidGlassQuality.ultra,
            child: LiquidGlassHost(enabled: true, child: child!),
          ),
        ),
      ),
      home: Builder(
        builder: (context) {
          page = context;
          return const ColoredBox(color: Color(0xFFFF0000));
        },
      ),
    ),
  );
  unawaited(
    showFormSheet<void>(
      context: page,
      props: const SheetProps(
        initialDetent: 1,
        fitsShortContent: true,
        glass: true,
      ),
      builder: (_) => const SizedBox(height: 300, child: Text('form')),
    ),
  );
}

void main() {
  for (final (kind, size) in [
    ('bottom sheet', _phone),
    ('card', const Size(1201, 803)),
  ]) {
    testWidgets('a $kind on glass opens on one capture of a still page', (
      tester,
    ) async {
      await _open(tester, size);

      var taken = 0;
      while (tester.binding.hasScheduledFrame) {
        final before = LiquidGlassDebug.captures;
        await tester.pump(const Duration(milliseconds: 16));
        if (LiquidGlassDebug.captures > before) {
          taken += LiquidGlassDebug.lastCapture!.snapshots;
        }
      }

      expect(SheetProvider.glassOf(tester.element(find.text('form'))), isTrue);
      expect(taken, 1);
    });
  }

  testWidgets('the rim line rounds each corner as a floating sheet does', (
    tester,
  ) async {
    await _open(tester, _phone, display: BorderRadius.circular(28));
    await tester.pumpAndSettle();

    final viewport = find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == '_SheetViewport',
    );
    final scale = (_phone.width - 2 * sheetFloatInset) / _phone.width;
    expect(
      tester.renderObject(viewport),
      paints..something((method, arguments) {
        if (method != #drawRSuperellipse) {
          return false;
        }
        final line = arguments.first as RSuperellipse;
        expect(line.tlRadiusX, moreOrLessEquals(28 * scale, epsilon: 0.5));
        expect(line.blRadiusX, moreOrLessEquals(38 * scale, epsilon: 0.5));
        return true;
      }),
    );
  });
}
