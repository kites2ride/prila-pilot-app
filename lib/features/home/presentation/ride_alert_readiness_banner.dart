import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/push/ride_alarm_service.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Below this iPhone output volume a ride alert may be missed.
const rideAlertMinVolume = 0.3;

/// The Pilot dismissed the Android Do Not Disturb banner this session.
final dndBannerDismissedProvider = StateProvider<bool>((ref) => false);

/// Compact, flat readiness strip shown on Pilot Home while Online (add it only when Online):
/// - Android without Do Not Disturb access: "Allow Do Not Disturb override" (dismissible; opens the system screen).
/// - iOS with the output volume below [rideAlertMinVolume]: "Turn up the side volume button".
///
/// Re-checked when it appears and whenever the app resumes (e.g. back from Settings).
class RideAlertReadinessBanner extends ConsumerStatefulWidget {
  const RideAlertReadinessBanner({super.key});

  @override
  ConsumerState<RideAlertReadinessBanner> createState() => _RideAlertReadinessBannerState();
}

class _RideAlertReadinessBannerState extends ConsumerState<RideAlertReadinessBanner> with WidgetsBindingObserver {
  var _needsDnd = false;
  var _lowVolume = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final alarm = ref.read(rideAlarmServiceProvider);
    final dnd = alarm.isAndroid && !await alarm.hasDndAccess();
    final volume = alarm.isIOS ? await alarm.getOutputVolume() : null;
    if (!mounted) return;
    setState(() {
      _needsDnd = dnd;
      _lowVolume = volume != null && volume < rideAlertMinVolume;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dismissed = ref.watch(dndBannerDismissedProvider);
    final l10n = AppLocalizations.of(context);
    if (_needsDnd && !dismissed) {
      return _Strip(
        key: const ValueKey('ride-alert-dnd-banner'),
        icon: Icons.notifications_paused_outlined,
        title: l10n.rideAlertDndBanner,
        hint: l10n.rideAlertDndBannerHint,
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(rideAlarmServiceProvider).requestDndAccess();
        },
        onDismiss: () => ref.read(dndBannerDismissedProvider.notifier).state = true,
        dismissLabel: l10n.rideAlertDismiss,
      );
    }
    if (_lowVolume) {
      return _Strip(
        key: const ValueKey('ride-alert-volume-banner'),
        icon: Icons.volume_down_outlined,
        title: l10n.rideAlertLowVolumeBanner,
        hint: l10n.rideAlertLowVolumeBannerHint,
      );
    }
    return const SizedBox.shrink();
  }
}

class _Strip extends StatelessWidget {
  const _Strip({super.key, required this.icon, required this.title, required this.hint, this.onTap, this.onDismiss, this.dismissLabel});
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final String? dismissLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 10, onDismiss == null ? 12 : 4, 10),
            child: Row(
              children: [
                Icon(icon, color: colors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: colors.primary)),
                      Text(hint, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: colors.muted)),
                    ],
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    key: const ValueKey('ride-alert-banner-dismiss'),
                    tooltip: dismissLabel,
                    icon: Icon(Icons.close, size: 18, color: colors.muted),
                    onPressed: onDismiss,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
