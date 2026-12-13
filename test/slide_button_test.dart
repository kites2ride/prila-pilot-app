import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_slide_button.dart';

Widget _host(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? PrilaTheme.light(),
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    ),
  ),
);

void main() {
  const width = 300.0; // track width inside the 16dp padding on a 332dp screen
  Future<void> drag(WidgetTester t, double dx) async {
    // The thumb shows the arrow normally and a spinner while locked.
    final arrow = find.byIcon(Icons.double_arrow_rounded);
    final thumb = arrow.evaluate().isNotEmpty ? arrow : find.byType(CircularProgressIndicator);
    final g = await t.startGesture(t.getCenter(thumb));
    await g.moveBy(Offset(dx, 0));
    await g.up();
    await t.pump();
  }

  testWidgets('fires once past 72% and locks with a spinner', (tester) async {
    tester.view.physicalSize = const Size(332, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var calls = 0;
    await tester.pumpWidget(
      _host(
        PrilaSlideButton(
          label: 'Slide to Accept',
          onSlideComplete: () async {
            calls++;
            await Future<void>.delayed(const Duration(milliseconds: 50));
            return true;
          },
        ),
      ),
    );
    final travel = width - 50 - 8;
    await drag(tester, travel * 0.8);
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    // Success: stays locked, cannot fire twice.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await drag(tester, -10);
    expect(calls, 1);
  });

  testWidgets('released before 72% springs back and does not fire', (tester) async {
    tester.view.physicalSize = const Size(332, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var calls = 0;
    await tester.pumpWidget(
      _host(
        PrilaSlideButton(
          label: 'Slide to Arrive',
          onSlideComplete: () async {
            calls++;
            return true;
          },
        ),
      ),
    );
    final before = tester.getCenter(find.byIcon(Icons.double_arrow_rounded)).dx;
    await drag(tester, (width - 58) * 0.5);
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(tester.getCenter(find.byIcon(Icons.double_arrow_rounded)).dx, closeTo(before, 0.5));
  });

  testWidgets('a failed call resets the thumb so the pilot can retry', (tester) async {
    tester.view.physicalSize = const Size(332, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var calls = 0;
    await tester.pumpWidget(
      _host(
        PrilaSlideButton(
          label: 'Slide to Complete Ride',
          trackColor: const Color(0xFFFFFFFF),
          onSlideComplete: () async {
            calls++;
            return calls > 1; // first attempt fails, second works
          },
        ),
        theme: PrilaTheme.dark(),
      ),
    );
    final start = tester.getCenter(find.byIcon(Icons.double_arrow_rounded)).dx;
    await drag(tester, (width - 58) * 0.9);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.getCenter(find.byIcon(Icons.double_arrow_rounded)).dx, closeTo(start, 0.5));
    await drag(tester, (width - 58) * 0.9);
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget); // second try worked: locked
  });
}
