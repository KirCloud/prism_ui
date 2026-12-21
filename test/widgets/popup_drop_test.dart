import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('a target with corners takes its drop of glass back as itself', (
    tester,
  ) async {
    late PopupOpen open;
    await tester.pumpWidget(
      HostApp(
        home: HostScaffold(
          body: Center(
            child: PopupAnchor(
              bare: true,
              targetRadius: 10,
              targetBuilder: (value) {
                open = value;
                return const SizedBox(width: 120, height: 40);
              },
              popupBuilder: (_) =>
                  const SizedBox(width: 200, height: 80, key: Key('popup')),
            ),
          ),
        ),
      ),
    );
    final anchor = tester.getRect(find.byType(PopupAnchor));
    final morph = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_PopupMorph',
    );

    open();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byKey(const Key('popup')))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 480));

    final box = tester.renderObject<RenderBox>(morph);
    final topLeft = box.globalToLocal(anchor.topLeft);
    final centerLeft = box.globalToLocal(anchor.centerLeft);
    final bottomCenter = box.globalToLocal(anchor.bottomCenter);
    expect(
      box,
      paints..path(
        includes: [topLeft + const Offset(4, 4), centerLeft],
        excludes: [
          centerLeft - const Offset(2, 0),
          bottomCenter + const Offset(0, 2),
        ],
      ),
    );
    await tester.pumpAndSettle();
  });
}
