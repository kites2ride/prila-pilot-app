import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/location_pair_tile.dart';
import 'package:pilot/core/widgets/otp_boxes.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/core/widgets/stat_tile.dart';

Widget _host(ThemeData theme, Widget child) => MaterialApp(
  theme: theme,
  home: Scaffold(
    extendBody: true,
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  for (final entry in {'light': PrilaTheme.light(), 'dark': PrilaTheme.dark()}.entries) {
    testWidgets('pilot UI primitives render without layout errors (${entry.key}, 320dp wide)', (tester) async {
      tester.view.physicalSize = const Size(320 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      var otp = '';
      await tester.pumpWidget(
        _host(
          entry.value,
          ListView(
            children: [
              const LocationPairTile(pickup: 'Hanamkonda Chowrasta', drop: 'Kazipet Railway Station'),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: const [
                    Expanded(
                      child: StatTile(label: "Today's Earnings", value: '₹0'),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: StatTile(label: 'Completed Trips', value: '0'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OtpBoxes(length: 4, onCompleted: (_) {}, onChanged: (v) => otp = v),
              const SizedBox(height: 12),
              const PrilaPrimaryButton(label: 'Start trip', onPressed: null),
              const SizedBox(height: 12),
              PrilaPrimaryButton(label: 'Accept', color: const Color(0xFF16A34A), height: 52, onPressed: () {}),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField).first, '4');
      await tester.pump();
      expect(otp, '4');
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom capsule fits four labels at 320dp (${entry.key})', (tester) async {
      tester.view.physicalSize = const Size(320 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      var tapped = -1;
      await tester.pumpWidget(
        MaterialApp(
          theme: entry.value,
          home: Scaffold(
            extendBody: true,
            body: const SizedBox.expand(),
            bottomNavigationBar: PrilaBottomNav(
              index: 0,
              onChanged: (i) => tapped = i,
              labels: const ['Requests', 'Earnings', 'Reviews', 'Wallet'],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Reviews'));
      expect(tapped, 2);
    });
  }
}
