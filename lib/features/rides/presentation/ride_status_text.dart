import 'package:pilot/l10n/app_localizations.dart';

/// Human-readable ride status for the pilot. Raw snake_case server values never reach the UI.
String formatRideStatus(AppLocalizations l10n, String? status) {
  switch (status) {
    case 'pilot_assigned':
    case 'pilot_arriving':
    case 'accepted':
    case 'en_route':
      return l10n.statusHeadingToPickup;
    case 'pilot_arrived':
    case 'arrived':
      return l10n.statusArrivedAskOtp;
    case 'in_progress':
    case 'started':
      return l10n.statusTripInProgress;
    default:
      // Unknown / future status: still readable ("some_status" -> "Some status").
      final words = (status ?? '').replaceAll('_', ' ').trim();
      if (words.isEmpty) return l10n.activeRide;
      return words[0].toUpperCase() + words.substring(1);
  }
}
