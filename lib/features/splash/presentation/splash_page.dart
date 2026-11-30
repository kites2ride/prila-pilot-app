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
    if (authed) {
      // KYC state lives on the server; refresh the cached word the router uses, but never
      // keep the pilot staring at the splash: slow or offline -> last known status.
      try {
        await ref.read(kycRepositoryProvider).fetchStatus().timeout(const Duration(milliseconds: 1500));
      } catch (_) {
        // Offline / slow: the router falls back to the last known status.
      }
    }
    if (!mounted) return;
    context.go(authed ? '/home' : '/permissions');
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
