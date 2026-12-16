import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Prila design rules (docs/UI_REFERENCE.md) so they cannot silently regress:
///  - zero gradients (strict),
///  - no heavy shadows on normal widgets: `elevation:` above 2 (strict),
///  - no raw `Colors.*` / `Color(0x...)` outside the theme token files,
///  - Lucide icons only (no Material `Icons.*`).
///
/// Ported from prila-customer-app. The pilot app predates the Lucide / token rules: it has no Lucide
/// dependency yet and still uses Material icons and some raw colours. Those two rules are therefore a
/// RATCHET: each file may use at most the count recorded below, and files not listed may use none. New code
/// must follow the rule; when you migrate a file, lower or delete its entry (the test also fails if a
/// baseline is higher than the real count, so the numbers can only go down).
const _rawColourBaseline = <String, int>{
  'core/widgets/otp_boxes.dart': 2,
  'core/widgets/pilot_info_card.dart': 2,
  'core/widgets/prila_primary_button.dart': 3,
  'core/widgets/prila_slide_button.dart': 3,
  'core/widgets/status_checklist.dart': 1,
  'features/auth/presentation/phone_login_page.dart': 8,
  'features/kyc/presentation/doc_capture_page.dart': 2,
  'features/kyc/presentation/doc_pill.dart': 2,
  'features/money/presentation/earnings_tab.dart': 9,
  'features/money/presentation/reviews_tab.dart': 2,
  'features/push/pilot_notification_service.dart': 2,
  'features/rides/presentation/active_ride_page.dart': 1,
};

const _materialIconBaseline = <String, int>{
  'core/widgets/empty_error_states.dart': 2,
  'core/widgets/eta_banner.dart': 1,
  'core/widgets/out_of_service_state.dart': 1,
  'core/widgets/pilot_info_card.dart': 3,
  'core/widgets/prila_slide_button.dart': 1,
  'core/widgets/radar_search_animation.dart': 1,
  'core/widgets/settings_tile.dart': 1,
  'core/widgets/status_checklist.dart': 1,
  'features/account/presentation/pilot_account_page.dart': 8,
  'features/gates/presentation/maintenance_page.dart': 1,
  'features/gates/presentation/update_page.dart': 1,
  'features/home/presentation/incoming_request_view.dart': 1,
  'features/home/presentation/pilot_home_shell.dart': 2,
  'features/home/presentation/pilot_readiness_card.dart': 3,
  'features/home/presentation/ride_alert_readiness_banner.dart': 3,
  'features/kyc/presentation/doc_capture_page.dart': 5,
  'features/kyc/presentation/doc_pill.dart': 5,
  'features/kyc/presentation/kyc_page.dart': 1,
  'features/kyc/presentation/kyc_review_page.dart': 5,
  'features/kyc/presentation/rules_page.dart': 4,
  'features/location/gps_warning_banner.dart': 1,
  'features/money/presentation/earnings_chart.dart': 1,
  'features/money/presentation/earnings_tab.dart': 3,
  'features/money/presentation/reviews_tab.dart': 2,
  'features/money/presentation/wallet_page.dart': 1,
  'features/onboarding/presentation/language_page.dart': 1,
  'features/onboarding/presentation/permissions_page.dart': 1,
  'features/rides/presentation/active_ride_page.dart': 6,
};

void main() {
  // Files allowed to define colours or paint with raw colours.
  bool exempt(String path) {
    final p = path.replaceAll('\\', '/');
    return p.endsWith('core/theme/prila_colors.dart') ||
        p.endsWith('core/theme/prila_theme.dart') ||
        p.contains('/l10n/') ||
        p.contains('core/maps/'); // canvas painting of map marker bitmaps
  }

  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !exempt(f.path))
      .toList();

  String rel(File f) => f.path.replaceAll('\\', '/').replaceFirst(RegExp(r'^lib/'), '');

  Map<String, List<String>> offenders(RegExp re) {
    final out = <String, List<String>>{};
    for (final f in files) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        if (re.hasMatch(line)) out.putIfAbsent(rel(f), () => []).add('${f.path}:${i + 1}: ${line.trim()}');
      }
    }
    return out;
  }

  void expectRatchet(Map<String, List<String>> found, Map<String, int> baseline, String what) {
    final problems = <String>[];
    found.forEach((file, hits) {
      final allowed = baseline[file] ?? 0;
      if (hits.length > allowed) {
        problems.add('$file: ${hits.length} $what (allowed $allowed)\n  ${hits.join('\n  ')}');
      }
    });
    baseline.forEach((file, allowed) {
      final n = found[file]?.length ?? 0;
      if (n < allowed) problems.add('$file: baseline is $allowed but only $n left: lower it in design_rules_test.dart');
    });
    expect(problems, isEmpty);
  }

  test('no gradients anywhere in app code', () {
    final hits = offenders(RegExp(r'\b(Linear|Radial|Sweep)Gradient\b|\bbrandGradient\b|ShaderMask'));
    expect(hits.values.expand((e) => e), isEmpty);
  });

  test('no heavy elevation on normal widgets', () {
    final heavy = offenders(RegExp(r'\belevation:\s*([3-9]|\d{2,})'));
    expect(heavy.values.expand((e) => e), isEmpty);
  });

  test('no new raw Colors.* or hex colours outside the token files (ratchet)', () {
    expectRatchet(offenders(RegExp(r'\bColors\.(?!transparent)[a-zA-Z]|Color\(0x')), _rawColourBaseline, 'raw colours');
  });

  test('no new Material Icons.* (Lucide only) (ratchet)', () {
    expectRatchet(offenders(RegExp(r'(?<![A-Za-z])Icons\.[a-z]')), _materialIconBaseline, 'Material icons');
  });
}
