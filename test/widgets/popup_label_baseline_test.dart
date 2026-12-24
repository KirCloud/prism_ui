import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('a detail set in another font shares its label\'s baseline', (
    tester,
  ) async {
    late PopupOpen open;
    await tester.pumpWidget(
      TestApp(
        homeBuilder: (child) => HostScaffold(body: Center(child: child)),
        child: PopupAnchor(
          targetBuilder: (value) {
            open = value;
            return const SizedBox(width: 40, height: 40);
          },
          popupBuilder: (_) => EmojiFont(
            family: 'Ahem',
            pattern: 'é',
            child: PopupMenu(
              items: [PopupMenuItem(label: 'é', detail: '4', onPressed: () {})],
            ),
          ),
        ),
      ),
    );
    open();
    await tester.pumpAndSettle();

    double baselineOf(String text) {
      final box = tester.renderObject<RenderBox>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      );
      final baseline = box.getDryBaseline(
        box.constraints,
        TextBaseline.alphabetic,
      );
      return box.localToGlobal(Offset(0, baseline!)).dy;
    }

    expect(baselineOf('4'), moreOrLessEquals(baselineOf('é')));
  });
}
