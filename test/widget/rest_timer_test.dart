import 'package:caliplan/ui/widgets/rest_timer_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

void main() {
  testWidgets('counts down, pauses, resumes and adds 15 seconds', (
    tester,
  ) async {
    final harness = await createHarness(tester);

    await tester.pumpWidget(
      wrapHarness(
        harness,
        const Scaffold(body: RestTimerSheet(initialSeconds: 2)),
      ),
    );
    await tester.pump();

    expect(find.text('0:02'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:01'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('PAUSED'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0:01'), findsOneWidget);

    await tester.tap(find.text('15s'));
    await tester.pump();
    expect(find.text('0:16'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:15'), findsOneWidget);
  });

  testWidgets('shows rest complete when the countdown reaches zero', (
    tester,
  ) async {
    final harness = await createHarness(tester);

    await tester.pumpWidget(
      wrapHarness(
        harness,
        const Scaffold(body: RestTimerSheet(initialSeconds: 1)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('REST COMPLETE'), findsOneWidget);

    // Let the periodic timer cancel itself before teardown.
    await tester.pump(const Duration(seconds: 1));
  });
}
