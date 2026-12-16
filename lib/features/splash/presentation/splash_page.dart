import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/theme/prila_colors.dart';
import 'package:pilot/core/widgets/prila_brand.dart';
import 'package:pilot/core/widgets/prila_pilot_badge.dart';
import 'package:pilot/features/analytics/data/analytics_repository.dart';
import 'package:pilot/features/auth/data/auth_repository.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Bootstrap config starts loading on its own (cached copy first, network refresh behind it);
    // the router re-checks maintenance / forced update when it lands, so splash never waits for it.
    ref.read(bootstrapProvider);
    ref.read(analyticsRepositoryProvider).track(name: 'app_open');
    final authed = await ref.read(authRepositoryProvider).hasSession();
    var target = authed ? '/home' : '/permissions';
    if (authed) {
      final repo = ref.read(kycRepositoryProvider);
      final tick = ref.read(kycSyncTickProvider.notifier);
      final known = await repo.knownStatus();
      if (known == 'approved') {
        // Returning approved pilot: show Home now, confirm in the background. If approval was
        // revoked, the router redirects away when the refresh lands.
        repo.fetchStatus().then((_) => tick.state++, onError: (_) {});
      } else {
        // Not approved (or never confirmed): the server decides. Unknown status waits longer, on this
        // splash, and is never guessed as "not started" (that flashed the KYC screen before Home).
        final wait = known == null
            ? const Duration(seconds: 10)
            : const Duration(milliseconds: 1500);
        try {
          await repo.fetchStatus().timeout(wait);
        } catch (_) {
          // Offline / slow: fall back to the last known status.
        }
        if (known == null && await repo.knownStatus() == null) target = '/kyc';
      }
    }
    if (!mounted) return;
    context.go(target);
  }

  @override
  Widget build(BuildContext context) {
    // Splash always uses the dark brand canvas (matches launcher icon and
    // native launch screen), regardless of the app theme.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: PrilaColors.dark.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PrilaMark(size: 120),
              const SizedBox(height: 28),
              const PrilaWordmark(height: 44, onDark: true),
              const SizedBox(height: 14),
              const PrilaPilotBadge(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
