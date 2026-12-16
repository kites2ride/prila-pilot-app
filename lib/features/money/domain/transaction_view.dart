import 'package:intl/intl.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// One earnings-list row in the pilot's words (server ledger codes never reach the UI).
class TxView {
  const TxView({required this.title, required this.subtitle, required this.signedPaise, this.rideId});

  final String title;
  final String subtitle;

  /// Positive = money to the pilot, negative = money out / taken.
  final int signedPaise;

  /// Set on trip rows (earning / cancellation fee): tapping opens Ride Details.
  final String? rideId;

  bool get isCredit => signedPaise >= 0;
}

/// Maps a ledger entry from `GET /pilot/earnings` to a display row.
/// Returns null for entries that only repeat other rows: `ride_gross` is just net + commission.
TxView? txView(AppLocalizations l10n, Map<dynamic, dynamic> tx) {
  final type = tx['type']?.toString() ?? '';
  final amount = (tx['amountPaise'] as num?)?.toInt() ?? 0;
  final meta = tx['meta'] is Map ? tx['meta'] as Map : const {};

  final (title, sign) = switch (type) {
    'ride_gross' => (null, 1),
    'pilot_net' => (l10n.txTripEarnings, 1),
    'platform_commission' => (l10n.txCommission, -1),
    'platform_fee' => (l10n.txPlatformFee, -1),
    'cash_collected' => (l10n.txCashCollected, 1),
    'incentive' => (l10n.txIncentive, 1),
    'payout' => (l10n.txPayout, -1),
    'dues_settlement' => (l10n.txDuesSettled, -1),
    'cancellation_fee' => (l10n.txCancellationFee, 1),
    'adjustment' => (l10n.txAdjustment, 1),
    // Future ledger type: "some_type" -> "Some type", never the raw code.
    _ => (_humanize(type), 1),
  };
  if (title == null) return null;

  final parts = <String>[];
  final at = DateTime.tryParse(tx['at']?.toString() ?? '')?.toLocal();
  if (at != null) parts.add(DateFormat('d MMM, h:mm a', l10n.localeName).format(at));
  if (type == 'pilot_net' && meta['cash'] is bool) {
    parts.add(meta['cash'] == true ? l10n.txCashTrip : l10n.txOnlineTrip);
  }
  // Ledger amounts are stored positive; adjustments keep their own sign.
  final signed = type == 'adjustment' ? amount : sign * amount.abs();
  final rideId = tx['rideId']?.toString();
  final isTrip = type == 'pilot_net' || type == 'cancellation_fee';
  return TxView(
    title: title,
    subtitle: parts.join('  •  '),
    signedPaise: signed,
    rideId: isTrip && rideId != null && rideId.isNotEmpty ? rideId : null,
  );
}

String _humanize(String code) {
  final words = code.replaceAll('_', ' ').trim();
  if (words.isEmpty) return '—';
  return words[0].toUpperCase() + words.substring(1);
}
