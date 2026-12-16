import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/maps/map_markers.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/core/widgets/prila_brand.dart';
import 'package:pilot/core/widgets/prila_map.dart';
import 'package:pilot/core/widgets/prila_pulse_dot.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/location/gps_warning_banner.dart';
import 'package:pilot/features/money/data/money_repository.dart';
import 'package:pilot/features/money/presentation/wallet_page.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/presentation/ride_status_text.dart';
import 'package:pilot/l10n/app_localizations.dart';

const _activeRideStatuses = {
  'pilot_assigned',
  'pilot_arriving',
  'pilot_arrived',
  'in_progress',
};

/// Today's net earnings + completed trips, shown in the top pill.
final homeTodayEarningsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
      return ref.watch(moneyRepositoryProvider).earnings('today');
    });

/// Cash dues have reached the blocking limit. The server owns the limit: it sends `duesBlocked`, or
/// `duesLimitPaise` next to `duesPaise`. Without either, nothing is blocked (no limit is invented here).
bool duesLimitReached(Map<String, dynamic>? wallet) {
  if (wallet == null) return false;
  if (wallet['duesBlocked'] == true) return true;
  final dues = (wallet['duesPaise'] as num?) ?? 0;
  final limit = wallet['duesLimitPaise'] as num?;
  return limit != null && limit > 0 && dues >= limit;
}

/// Requests tab (idle / online / on-trip): live map full-screen, a solid top bar (logo · duty · profile) and
/// ONE solid panel docked flush above the bottom nav (no floating gaps). Toggle logic stays in the shell;
/// this widget only presents and forwards.
class RequestsHomeView extends ConsumerStatefulWidget {
  const RequestsHomeView({
    super.key,
    required this.online,
    required this.toggling,
    required this.onToggle,
    required this.onOpenEarnings,
  });

  final bool online;
  final bool toggling;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpenEarnings;

  @override
  ConsumerState<RequestsHomeView> createState() => _RequestsHomeViewState();
}

class _RequestsHomeViewState extends ConsumerState<RequestsHomeView> {
  final _sheetKey = GlobalKey();
  GoogleMapController? _map;
  double _sheetHeight = 0;
  bool _centered = false;

  void _measureSheet() {
    final h = (_sheetKey.currentContext?.size?.height) ?? 0;
    if (h != _sheetHeight && mounted) setState(() => _sheetHeight = h);
  }

  void _moveTo(LatLng p, {required bool animate}) {
    final update = CameraUpdate.newLatLngZoom(p, 16);
    if (animate) {
      unawaited(_map?.animateCamera(update));
    } else {
      unawaited(_map?.moveCamera(update));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureSheet());

    final me = ref.watch(pilotPositionProvider).valueOrNull;
    ref.listen(pilotPositionProvider, (_, next) {
      final p = next.valueOrNull;
      if (p != null && !_centered && _map != null) {
        _centered = true;
        _moveTo(p, animate: false);
      }
    });

    final ride = ref.watch(pilotOfferProvider).valueOrNull;
    final status = ride?['status'] as String?;
    final onTrip = status != null && _activeRideStatuses.contains(status);
    final kyc = ref.watch(kycStatusProvider).valueOrNull;
    final shakthi = kyc?.shakthi ?? const ShakthiState();
    final wallet = ref.watch(walletProvider).valueOrNull;
    final kycBlocked = kyc != null && (!kyc.isApproved || kyc.needsReupload);
    final duesBlocked = duesLimitReached(wallet);
    // Rejected KYC: GO stays disabled until the flagged document is re-uploaded and resubmitted.
    final kycReupload = kyc?.needsReupload ?? false;
    final canToggle =
        !(shakthi.safetyPaused && !widget.online) &&
        !(kycReupload && !widget.online);

    final icons = ref
        .watch(
          mapMarkerIconsProvider(
            MarkerPalette(
              dpr: MediaQuery.devicePixelRatioOf(context),
              pickup: colors.pickup,
              drop: colors.drop,
              pilot: colors.primary,
            ),
          ),
        )
        .valueOrNull;

    void toggle(bool v) {
      HapticFeedback.mediumImpact();
      widget.onToggle(v);
    }

    // The shell's extended-body Scaffold reports the bottom nav height as bottom padding. The panel sits
    // directly on the nav (the nav's own 1dp top border is the divider): no gap, nothing shows between.
    final navHeight = MediaQuery.paddingOf(context).bottom;
    final mapBottom = navHeight + _sheetHeight;
    final showGo = !widget.online && !onTrip;

    return Stack(
      children: [
        Positioned.fill(
          child: PrilaMap(
            padding: EdgeInsets.only(bottom: mapBottom, top: 96),
            markers: {
              if (icons != null && me != null)
                Marker(
                  markerId: const MarkerId('me'),
                  position: me,
                  icon: icons.pilot,
                  anchor: const Offset(.5, .5),
                  flat: true,
                ),
            },
            onMapCreated: (c) {
              _map = c;
              final p = ref.read(pilotPositionProvider).valueOrNull;
              if (p != null && !_centered) {
                _centered = true;
                _moveTo(p, animate: false);
              }
            },
          ),
        ),
        // Top bar: logo + PILOT · duty toggle over today's earnings · profile. Solid surface so map street
        // names never run under the status bar.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        const _BrandCluster(),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _DutyPill(
                                online: widget.online || onTrip,
                                toggling: widget.toggling,
                                onTap: canToggle && !onTrip
                                    ? () => toggle(!widget.online)
                                    : null,
                              ),
                              const SizedBox(height: 4),
                              _EarningsPill(onTap: widget.onOpenEarnings),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: l10n.pilotAccount,
                          child: _MapChip(
                            height: 48,
                            width: 48,
                            circle: true,
                            onTap: () => context.push('/account'),
                            child: Icon(
                              CupertinoIcons.person,
                              size: 22,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const GpsWarningBanner(),
                ],
              ),
            ),
          ),
        ),
        // Map controls just above the docked panel: SOS left, GO centre (off duty), recenter right.
        Positioned(
          left: 16,
          right: 16,
          bottom: mapBottom + 12,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: (widget.online || onTrip)
                      ? Semantics(
                          button: true,
                          label: l10n.sos,
                          child: _MapChip(
                            height: 48,
                            width: 48,
                            circle: true,
                            borderColor: colors.danger,
                            onTap: () {
                              final id = onTrip ? (ride?['id'] as String?) : null;
                              if (id != null) {
                                HelpRouter.open(context, HelpContext.activeRide(id));
                              } else {
                                HelpRouter.openSafety(context);
                              }
                            },
                            child: Text(
                              l10n.sos,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: colors.danger,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              if (showGo)
                _GoButton(
                  toggling: widget.toggling,
                  onTap: canToggle ? () => toggle(true) : null,
                )
              else
                const SizedBox(width: 72),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Semantics(
                    button: true,
                    label: l10n.recenterMap,
                    child: _MapChip(
                      height: 48,
                      width: 48,
                      circle: true,
                      onTap: () {
                        final p = ref.read(pilotPositionProvider).valueOrNull;
                        if (p != null) _moveTo(p, animate: true);
                      },
                      child: Icon(
                        CupertinoIcons.location_fill,
                        size: 22,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // The ONE docked panel: flush with the bottom nav, top corners rounded, 1dp border. Its bottom
        // border is tucked under the nav so only the nav's top divider shows.
        Positioned(
          left: 0,
          right: 0,
          bottom: navHeight - 1,
          child: Container(
            key: _sheetKey,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!onTrip) ...[
                  Builder(
                    builder: (context) {
                      final first = pilotFirstName(
                        kyc?.name ?? kyc?.profile.name,
                      );
                      return Text(
                        first == null
                            ? l10n.welcomeBack
                            : l10n.welcomeBackName(first),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                if (onTrip && ride != null)
                  _ActiveRideBanner(
                    status: status,
                    onResume: () {
                      final id = ride['id'] as String?;
                      if (id != null) context.push('/ride/$id');
                    },
                  )
                else if (widget.online)
                  const _OnlineStrip()
                else
                  const _OfflineHeader(),
                if (!widget.online &&
                    !onTrip &&
                    shakthi.eligible &&
                    !shakthi.safetyPaused) ...[
                  const SizedBox(height: 8),
                  _ShakthiRow(state: shakthi),
                ],
                if (shakthi.safetyPaused) ...[
                  const SizedBox(height: 8),
                  _BlockerStrip(
                    icon: CupertinoIcons.shield,
                    label: l10n.safetyPausedBanner,
                  ),
                ],
                if (kycBlocked) ...[
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) {
                      final badge = KycBadge.of(kyc.status);
                      return _BlockerStrip(
                        icon: CupertinoIcons.doc_text,
                        label: kycReupload
                            ? l10n.kycActionNeeded
                            : badge.label(l10n),
                        onTap: () async {
                          await context.push(
                            kycReupload ? '/kyc' : (badge.route ?? '/kyc'),
                          );
                          ref.invalidate(kycStatusProvider);
                        },
                      );
                    },
                  ),
                ],
                if (duesBlocked) ...[
                  const SizedBox(height: 8),
                  _BlockerStrip(
                    icon: CupertinoIcons.creditcard,
                    label: l10n.cashDuesLimitReached,
                    onTap: () async {
                      await context.push('/wallet');
                      ref.invalidate(walletProvider);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Real `prila` wordmark + flat dark PILOT pill.
class _BrandCluster extends StatelessWidget {
  const _BrandCluster();

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PrilaWordmark(height: 22),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            PrilaBrandAssets.pilotTag,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: colors.onPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// OFF DUTY (neutral) / ON DUTY (soft green) toggle pill. 48dp tall tap target.
class _DutyPill extends StatelessWidget {
  const _DutyPill({
    required this.online,
    required this.toggling,
    required this.onTap,
  });
  final bool online;
  final bool toggling;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final label = online ? l10n.dutyOn : l10n.dutyOff;
    final fill = online
        ? Color.alphaBlend(
            colors.pickup.withValues(alpha: 0.14),
            colors.surface,
          )
        : colors.subtle;
    final edge = online ? colors.pickup : colors.border;
    final shape = StadiumBorder(
      side: BorderSide(color: edge, width: online ? 1.5 : 1),
    );
    return Semantics(
      button: true,
      toggled: online,
      label: label,
      child: Material(
        color: fill,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: toggling ? null : onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 128),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (toggling)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: online
                            ? colors.pickup
                            : colors.muted.withValues(alpha: 0.7),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: colors.primary,
                      ),
                    ).prilaPop(context, trigger: online),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round GO button floating just above the docked panel while off duty.
class _GoButton extends StatelessWidget {
  const _GoButton({required this.toggling, required this.onTap});
  final bool toggling;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Semantics(
      button: true,
      label: l10n.goButton,
      child: Material(
        color: onTap == null ? colors.muted : colors.pickup,
        shape: CircleBorder(side: BorderSide(color: colors.surface, width: 3)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: toggling ? null : onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 72,
            height: 72,
            child: Center(
              child: toggling
                  ? const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(
                      l10n.goButton,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: colors.onPrimary,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Off duty: plain "You're offline" header inside the docked panel.
class _OfflineHeader extends StatelessWidget {
  const _OfflineHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.youAreOffline,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.goOnlineHint,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: colors.muted,
          ),
        ),
      ],
    );
  }
}

/// On duty: soft-green status strip.
class _OnlineStrip extends StatelessWidget {
  const _OnlineStrip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colors.pickup.withValues(alpha: 0.12),
          colors.surface,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.pickup.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const PrilaPulseDot(size: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.onlineFindingTrips,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Flat surface chip floating over the map (bordered, no shadow-heavy elevation).
class _MapChip extends StatelessWidget {
  const _MapChip({
    required this.child,
    required this.height,
    this.width,
    this.padding,
    this.circle = false,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final double height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final bool circle;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final shape = circle
        ? CircleBorder(
            side: BorderSide(
              color: borderColor ?? colors.border,
              width: borderColor == null ? 1 : 1.5,
            ),
          )
        : StadiumBorder(side: BorderSide(color: borderColor ?? colors.border));
    return Material(
      color: colors.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Container(
          height: height,
          width: width,
          padding: padding,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _EarningsPill extends ConsumerWidget {
  const _EarningsPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final today = ref.watch(homeTodayEarningsProvider);
    final text = today.maybeWhen(
      data: (d) {
        final rupees = ((d['netPaise'] as num?) ?? 0) / 100;
        return l10n.earningsPillToday(
          '₹${_group(rupees.round())}',
          (d['trips'] as num?)?.toInt() ?? 0,
        );
      },
      orElse: () => '—',
    );
    return Semantics(
      button: true,
      label: text,
      child: _MapChip(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        onTap: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: colors.primary,
              fontFeatures: PrilaTheme.tabular,
            ),
          ),
        ),
      ),
    );
  }

  /// 1240 -> 1,240 (Indian grouping: 124000 -> 1,24,000).
  static String _group(int n) {
    final s = n.abs().toString();
    if (s.length <= 3) return n < 0 ? '-$s' : s;
    final head = s.substring(0, s.length - 3);
    final tail = s.substring(s.length - 3);
    final parts = <String>[];
    for (var i = head.length; i > 0; i -= 2) {
      parts.insert(0, head.substring(i - 2 < 0 ? 0 : i - 2, i));
    }
    return '${n < 0 ? '-' : ''}${parts.join(',')},$tail';
  }
}

/// High-contrast trip banner: status in plain words + Resume CTA.
class _ActiveRideBanner extends StatelessWidget {
  const _ActiveRideBanner({required this.status, required this.onResume});
  final String? status;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onResume,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                const PrilaPulseDot(size: 8),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.activeRideBanner(formatRideStatus(l10n, status)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.resumeTrip,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact Shakthi-Only switch row (verified women pilots). The daytime-parcels switch shows only while ON.
class _ShakthiRow extends ConsumerStatefulWidget {
  const _ShakthiRow({required this.state});
  final ShakthiState state;

  @override
  ConsumerState<_ShakthiRow> createState() => _ShakthiRowState();
}

class _ShakthiRowState extends ConsumerState<_ShakthiRow> {
  bool _busy = false;

  Future<void> _save({bool? onlyMode, bool? allowDaytimeParcels}) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(pilotRideRepositoryProvider)
          .setShakthiPreferences(
            onlyMode: onlyMode,
            allowDaytimeParcels: allowDaytimeParcels,
          );
      ref.invalidate(kycStatusProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e is AppFailure ? e.message : e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final s = widget.state;
    Widget row(
      String title,
      String? subtitle,
      bool value,
      ValueChanged<bool>? onChanged, {
      double titleSize = 14.5,
    }) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          row(
            l10n.shakthiOnlyModeTitle,
            l10n.shakthiOnlyModeSubtitle,
            s.onlyMode,
            _busy ? null : (v) => _save(onlyMode: v),
          ),
          if (s.onlyMode)
            row(
              l10n.shakthiDaytimeParcels,
              null,
              s.allowDaytimeParcels,
              _busy ? null : (v) => _save(allowDaytimeParcels: v),
              titleSize: 13,
            ),
        ],
      ),
    );
  }
}

/// Tappable (or static) warning row shown only when the pilot cannot work yet.
class _BlockerStrip extends StatelessWidget {
  const _BlockerStrip({required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Material(
      color: colors.danger.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.danger.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: colors.danger),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
              if (onTap != null)
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: colors.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
