import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/skeletons.dart';

void main() {
  testWidgets('entrance is fast; reduce-motion leaves the widget untouched', (tester) async {
    PrilaMotion.enabled = true;
    addTearDown(() => PrilaMotion.enabled = false);
    Widget host({bool reduce = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Builder(builder: (c) => const Text('row').prilaEnter(c)),
      ),
    );
    final fades = find.ancestor(of: find.text('row'), matching: find.byType(FadeTransition));
    await tester.pumpWidget(host(reduce: true));
    final baseline = tester.widgetList(fades).length;
    await tester.pumpWidget(host());
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.widgetList(fades).length, baseline + 1);
    await tester.pump(PrilaMotion.slow);
    expect(tester.widget<FadeTransition>(fades.first).opacity.value, 1);
  });

  testWidgets('list skeleton renders flat in light and dark without overflow on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final theme in [PrilaTheme.light(), PrilaTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: ListSkeleton()),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });
}
