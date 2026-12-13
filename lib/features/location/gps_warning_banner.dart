import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/location/gps_watchdog.dart';
import 'package:pilot/features/location/location_gateway.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Mirror of the shell's watchdog so any screen (home, trip) can show the banner.
final gpsWarningProvider = StateProvider<GpsWarning>((ref) => GpsWarning.none);

/// Flat warning strip with a "Turn on GPS" button. Settings open only from the tap, and only while
/// the app is resumed.
class GpsWarningBanner extends ConsumerWidget {
  const GpsWarningBanner({super.key, this.gateway = const GeolocatorGateway()});
  final LocationGateway gateway;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warning = ref.watch(gpsWarningProvider);
    if (warning == GpsWarning.none) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = warning == GpsWarning.activeRide ? l10n.gpsBannerActiveRide : l10n.gpsBannerGrace;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.danger),
        ),
        child: Row(
          children: [
            Icon(Icons.location_off_outlined, color: colors.danger, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: colors.primary),
              ),
            ),
            TextButton(
              onPressed: () {
                final s = SchedulerBinding.instance.lifecycleState;
                if (s != null && s != AppLifecycleState.resumed) return;
                HapticFeedback.selectionClick();
                gateway.openLocationSettings();
              },
              child: Text(l10n.turnOnGps),
            ),
          ],
        ),
      ),
    );
  }
}
