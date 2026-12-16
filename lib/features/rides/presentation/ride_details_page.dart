import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart' show vehicleTypeLabel;
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/domain/ride_details_view.dart';
import 'package:pilot/features/rides/presentation/rate_card_sheet.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/l10n/app_localizations.dart';

final rideDetailsProvider = FutureProvider.autoDispose.family<RideDetailsView, String>((ref, id) async {
  final raw = await ref.watch(pilotRideRepositoryProvider).get(id);
  return RideDetailsView.fromJson(raw);
});

/// Trip receipt, opened from an Earnings row. Deliberately not linked from Reviews (those stay anonymous).
class RideDetailsPage extends ConsumerWidget {
  const RideDetailsPage({super.key, required this.rideId});
  final String rideId;

  static Future<void> open(BuildContext context, String rideId) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RideDetailsPage(rideId: rideId)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(rideDetailsProvider(rideId));
    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const ListSkeleton(),
          error: (e, _) => Column(
            children: [
              _Header(title: '', subtitle: null, onHelp: null),
              Expanded(
                child: ErrorState(
                  message: loadErrorText(l10n, e),
                  onRetry: () => ref.invalidate(rideDetailsProvider(rideId)),
                ),
              ),
            ],
          ),
          data: (v) => _Body(view: v),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.view});
  final RideDetailsView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final locale = l10n.localeName;
    final vehicle = vehicleTypeLabel(l10n, view.serviceType);
    final km = view.distanceKm.toStringAsFixed(2);
    final min = view.durationMin.toStringAsFixed(1);
    final perKm = view.earnedPerKmPaise;

    final facts = <String>[
      if (view.cancelled) l10n.earnFactCancelled,
      if (!view.cancelled)
        view.commissionPaise <= 0
            ? l10n.earnFactNoCommission
            : l10n.earnFactCommission('${view.commissionPercent}'),
      if (!view.cancelled && perKm != null && perKm > 0) l10n.earnFactPerKm(inrText(perKm)),
      if (view.surgePaise > 0) l10n.earnFactSurge(inrText(view.surgePaise)),
      if (view.boostPaise > 0) l10n.earnFactBoost(inrText(view.boostPaise)),
    ];

    return Column(
      children: [
        _Header(
          title: l10n.rideDetailsTitle(vehicle),
          subtitle: view.at == null ? null : rideStamp(view.at!, locale),
          onHelp: () => HelpRouter.open(context, HelpContext.ride(view.displayId)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // Card 1: status
              PrilaCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(fontSize: 14.5, color: colors.secondary),
                          children: [
                            TextSpan(text: '${l10n.rideIdLabel} : ${RideDetailsView.idPrefix}'),
                            TextSpan(
                              text: view.idSuffix,
                              style: TextStyle(fontWeight: FontWeight.w800, color: colors.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      view.cancelled ? l10n.rideStatusCancelled : l10n.rideStatusCompleted,
                      key: const Key('ride-status'),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: view.cancelled ? colors.muted : colors.pickup,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Card 2: your earning (text only)
              PrilaCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.yourEarning,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      inrText(view.earningPaise),
                      key: const Key('ride-earning'),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                        fontFeatures: PrilaTheme.tabular,
                      ),
                    ),
                    if (view.distanceKm > 0 || view.durationMin > 0)
                      Text(
                        l10n.rideDistanceTime(km, min),
                        style: TextStyle(fontSize: 13.5, color: colors.muted, fontFeatures: PrilaTheme.tabular),
                      ),
                    const SizedBox(height: 14),
                    for (final f in facts)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(LucideIcons.checkCircle2, size: 18, color: colors.pickup),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(f, style: TextStyle(fontSize: 14, height: 1.35, color: colors.primary)),
                            ),
                          ],
                        ),
                      ),
                    if (!view.cancelled) ...[
                      const SizedBox(height: 14),
                      _OutlinePill(
                        key: const Key('view-rate-card'),
                        label: l10n.viewRateCard,
                        onTap: () => RateCardSheet.show(context, view),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Card 3: pickup + drop
              PrilaCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pickupDropInfo,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.primary),
                    ),
                    const SizedBox(height: 14),
                    _RoutePoint(
                      pickup: true,
                      title: l10n.pickupPoint,
                      address: view.pickup,
                      showLine: true,
                    ),
                    _RoutePoint(
                      pickup: false,
                      title: view.distanceKm > 0 ? l10n.dropPointKm(km) : l10n.dropPoint,
                      address: view.drop,
                      showLine: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Card 4: payment
              PrilaCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.paymentInfo,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.primary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!view.cancelled) ...[
                      _MoneyRow(l10n.customerFare, inrText(view.farePaise)),
                      if (view.waitingPaise > 0) _MoneyRow(l10n.waitingCharge, '+${inrText(view.waitingPaise)}'),
                      if (view.surgePaise > 0) _MoneyRow(l10n.surgeCharge, '+${inrText(view.surgePaise)}'),
                      if (view.boostPaise > 0) _MoneyRow(l10n.riderBoost, '+${inrText(view.boostPaise)}'),
                      _MoneyRow(
                        l10n.platformFeeCommission,
                        view.commissionPaise > 0 ? '−${inrText(view.commissionPaise)}' : inrText(0),
                      ),
                      const SizedBox(height: 6),
                      _DashedDivider(color: colors.border),
                      const SizedBox(height: 10),
                    ],
                    _MoneyRow(l10n.totalEarning, inrText(view.earningPaise), bold: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle, required this.onHelp});
  final String title;
  final String? subtitle;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(LucideIcons.arrowLeft, color: colors.primary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: colors.primary),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    key: const Key('ride-stamp'),
                    style: TextStyle(fontSize: 12.5, color: colors.muted, fontFeatures: PrilaTheme.tabular),
                  ),
              ],
            ),
          ),
          if (onHelp != null) ...[
            const SizedBox(width: 8),
            Material(
              color: colors.surface,
              shape: StadiumBorder(side: BorderSide(color: colors.border)),
              child: InkWell(
                key: const Key('ride-help'),
                customBorder: const StadiumBorder(),
                onTap: onHelp,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.headset, size: 16, color: colors.primary),
                      const SizedBox(width: 6),
                      Text(
                        l10n.helpLabel,
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: colors.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OutlinePill extends StatelessWidget {
  const _OutlinePill({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: colors.surface,
        shape: StadiumBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.primary),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(LucideIcons.arrowRight, size: 16, color: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Filled dot / down arrow joined by a hairline.
class _RoutePoint extends StatelessWidget {
  const _RoutePoint({required this.pickup, required this.title, required this.address, required this.showLine});
  final bool pickup;
  final String title;
  final String address;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 3),
                pickup
                    ? Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: colors.pickup),
                      )
                    : Icon(LucideIcons.arrowDown, size: 16, color: colors.danger),
                if (showLine) Expanded(child: Container(width: 1, color: colors.border)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLine ? 18 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                      fontFeatures: PrilaTheme.tabular,
                    ),
                  ),
                  if (address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(address, style: TextStyle(fontSize: 13.5, height: 1.4, color: colors.muted)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final style = TextStyle(
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? colors.primary : colors.secondary,
      fontFeatures: PrilaTheme.tabular,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(value, style: style.copyWith(fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 1, width: double.infinity, child: CustomPaint(painter: _DashPainter(color)));
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset((x + 4).clamp(0, size.width), 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
