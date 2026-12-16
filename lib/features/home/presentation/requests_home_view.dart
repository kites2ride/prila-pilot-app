import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart' show kNavBottomSpace;
import 'package:pilot/core/widgets/prila_brand.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/core/widgets/prila_pulse_dot.dart';
import 'package:pilot/core/widgets/stat_tile.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/home/presentation/order_card.dart';
import 'package:pilot/features/home/presentation/pilot_readiness_card.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/money/data/money_repository.dart';
import 'package:pilot/features/money/presentation/wallet_page.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
import 'package:pilot/features/rides/presentation/ride_status_text.dart';
import 'package:pilot/l10n/app_localizations.dart';

const _activeRideStatuses = {
  'pilot_assigned',
  'pilot_arriving',
  'pilot_arrived',
  'in_progress',
};

/// Today's net earnings + completed trips, shown in the two stat tiles.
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

/// Requests tab: a scrolling, map-free home. Brand row, greeting, Online / Offline card, blocker strips,
/// today's stats, then the incoming-request area (offer cards, waiting or offline prompt).
/// Toggle / skip / accept logic stays in the shell; this widget only presents and forwards.
class RequestsHomeView extends ConsumerWidget {
  const RequestsHomeView({
    super.key,
    required this.online,
    required this.toggling,
    required this.onToggle,
    this.onSkipOffer,
    this.onAcceptOffer,
  });

  final bool online;
  final bool toggling;
  final ValueChanged<bool> onToggle;

  /// Skip / accept for the incoming offer. Accept returns true when accepted, false when it failed.
  final Future<void> Function(Map<String, dynamic> ride)? onSkipOffer;
  final Future<bool> Function(Map<String, dynamic> ride)? onAcceptOffer;

  String _inr(int? paise) => '₹${((paise ?? 0) / 100).toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final ride = ref.watch(pilotOfferProvider).valueOrNull;
    final status = ride?['status'] as String?;
    final isActive = status != null && _activeRideStatuses.contains(status);
    final isOffer = status == 'searching';
    final kyc = ref.watch(kycStatusProvider).valueOrNull;
    final shakthi = kyc?.shakthi ?? const ShakthiState();
    final duesBlocked = duesLimitReached(ref.watch(walletProvider).valueOrNull);
    // Rejected KYC: going Online stays disabled until the flagged document is re-uploaded and resubmitted.
    final kycReupload = kyc?.needsReupload ?? false;
    final canToggle = online || !(shakthi.safetyPaused || kycReupload);
    final firstName = pilotFirstName(kyc?.name ?? kyc?.profile.name);
    final today = ref.watch(homeTodayEarningsProvider);
    final netLabel = today.maybeWhen(
      data: (d) => _inr((d['netPaise'] as num?)?.toInt()),
      orElse: () => '—',
    );
    final tripsLabel = today.maybeWhen(
      data: (d) => '${(d['trips'] as num?)?.toInt() ?? 0}',
      orElse: () => '—',
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, kNavBottomSpace),
        children: [
          Row(
            children: [
              const PrilaWordmark(height: 26),
              const SizedBox(width: 8),
              const _PilotPill(),
              const Spacer(),
              _AvatarButton(onTap: () => context.push('/account')),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            firstName == null ? l10n.helloPilot : l10n.helloName(firstName),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 16),
          _StatusCard(
            online: online,
            toggling: toggling,
            subtitle: !online
                ? l10n.goOnlineHint
                : (isActive || isOffer)
                ? null
                : l10n.waitingOffers,
            // Toggle logic stays in the shell (_setOnline); only the haptic is added here.
            onChanged: canToggle
                ? (v) {
                    HapticFeedback.mediumImpact();
                    onToggle(v);
                  }
                : null,
          ),
          if (shakthi.safetyPaused) ...[
            const SizedBox(height: 12),
            _BlockerStrip(
              icon: LucideIcons.shield,
              label: l10n.safetyPausedBanner,
            ),
          ],
          if (kycReupload) ...[
            const SizedBox(height: 12),
            _BlockerStrip(
              icon: LucideIcons.fileText,
              label: l10n.kycActionNeeded,
              borderColor: Theme.of(context).colorScheme.error,
              onTap: () async {
                await context.push('/kyc');
                ref.invalidate(kycStatusProvider);
              },
            ),
          ],
          if (duesBlocked) ...[
            const SizedBox(height: 12),
            _BlockerStrip(
              icon: LucideIcons.creditCard,
              label: l10n.cashDuesLimitReached,
              onTap: () async {
                await context.push('/wallet');
                ref.invalidate(walletProvider);
              },
            ),
          ],
          if (shakthi.eligible && !shakthi.safetyPaused) ...[
            const SizedBox(height: 12),
            _ShakthiCard(state: shakthi),
          ],
          const SizedBox(height: 16),
          if (online && isActive && ride != null)
            _ActiveRideCard(
              ride: ride,
              onResume: () {
                final id = ride['id'] as String?;
                if (id != null) context.push('/ride/$id');
              },
            ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StatTile(
                    label: l10n.todaysEarnings,
                    value: netLabel,
                    onTap: () => ref.invalidate(homeTodayEarningsProvider),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: l10n.completedTrips,
                    value: tripsLabel,
                    onTap: () => ref.invalidate(homeTodayEarningsProvider),
                  ),
                ),
              ],
            ),
          ),
          if (online && isOffer && ride != null) ...[
            const SizedBox(height: 16),
            OrderCard(
              key: ValueKey(ride['id']),
              ride: ride,
              onSkip: () => onSkipOffer?.call(ride) ?? Future<void>.value(),
              onAccept: () => onAcceptOffer?.call(ride) ?? Future.value(false),
            ),
          ],
          const SizedBox(height: 16),
          const PilotReadinessCard(),
          const SizedBox(height: 28),
          const PilotBrandFooter(),
        ],
      ),
    );
  }
}

/// Online / Offline card. Online: faint green tint + green border + breathing dot. Offline: flat neutral.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.online,
    required this.toggling,
    required this.onChanged,
    this.subtitle,
  });
  final bool online;
  final bool toggling;
  final String? subtitle;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return AnimatedContainer(
      duration: PrilaMotion.reduced(context)
          ? Duration.zero
          : PrilaMotion.normal,
      curve: PrilaMotion.curve,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: online
            ? Color.alphaBlend(
                colors.pickup.withValues(alpha: 0.07),
                colors.surface,
              )
            : colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: online ? colors.pickup.withValues(alpha: 0.5) : colors.border,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: online
                ? const PrilaPulseDot(size: 8)
                : Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.muted.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  online ? l10n.youAreOnline : l10n.youAreOffline,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ).prilaPop(context, trigger: online),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: colors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (toggling)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Switch(value: online, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Shakthi-Only Mode switch (verified women pilots). The secondary toggle shows only while the mode is ON.
class _ShakthiCard extends ConsumerStatefulWidget {
  const _ShakthiCard({required this.state});
  final ShakthiState state;

  @override
  ConsumerState<_ShakthiCard> createState() => _ShakthiCardState();
}

class _ShakthiCardState extends ConsumerState<_ShakthiCard> {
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
    return PrilaCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.shakthiOnlyModeTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ).prilaPop(context, trigger: s.onlyMode),
                    const SizedBox(height: 2),
                    Text(
                      l10n.shakthiOnlyModeSubtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: s.onlyMode,
                onChanged: _busy ? null : (v) => _save(onlyMode: v),
              ),
            ],
          ),
          if (s.onlyMode) ...[
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.shakthiDaytimeParcels,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.primary,
                    ),
                  ),
                ),
                Switch(
                  value: s.allowDaytimeParcels,
                  onChanged: _busy
                      ? null
                      : (v) => _save(allowDaytimeParcels: v),
                ),
              ],
            ).prilaEnter(context),
          ],
        ],
      ),
    );
  }
}

/// Trip in progress: status in plain words, one big "Resume trip" button.
class _ActiveRideCard extends StatelessWidget {
  const _ActiveRideCard({required this.ride, required this.onResume});

  final Map<String, dynamic> ride;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final pickup = ride['pickup'] is Map ? placeName(ride['pickup'], '') : '';
    final drop = ride['drop'] is Map ? placeName(ride['drop'], '') : '';
    final preview = [pickup, drop].where((e) => e.isNotEmpty).join('  →  ');
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onResume,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.primary, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const PrilaPulseDot(size: 8),
                  const SizedBox(width: 8),
                  Text(
                    l10n.activeRide.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: colors.pickup,
                    ),
                  ),
                  if (preview.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                formatRideStatus(l10n, ride['status'] as String?),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 14),
              PrilaPrimaryButton(
                label: l10n.resumeTrip,
                height: 46,
                fontSize: 15,
                onPressed: onResume,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable (or static) warning row shown only when the pilot cannot work yet.
class _BlockerStrip extends StatelessWidget {
  const _BlockerStrip({
    required this.icon,
    required this.label,
    this.onTap,
    this.borderColor,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Defaults to the translucent danger tone; the KYC alert passes the theme error colour.
  final Color? borderColor;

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
            border: Border.all(
              color: borderColor ?? colors.danger.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: borderColor ?? colors.danger),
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
                Icon(LucideIcons.chevronRight, size: 16, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact dark "PILOT" tag next to the wordmark.
class _PilotPill extends StatelessWidget {
  const _PilotPill();

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(999),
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
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).pilotAccount,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surface,
            border: Border.all(color: colors.border),
          ),
          child: Icon(LucideIcons.user, size: 22, color: colors.primary),
        ),
      ),
    );
  }
}
