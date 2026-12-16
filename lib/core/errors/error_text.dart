import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Rider-readable text for a failed load. Never the raw exception: offline gets its own line,
/// everything else the generic "couldn't load" in the pilot's language.
String loadErrorText(AppLocalizations l10n, Object error) =>
    error is NetworkFailure ? l10n.errorOffline : l10n.errorLoadFailed;

/// Text for a failed action (accept / skip / payout): the server's own sentence for a known server
/// failure, otherwise the same localized fallbacks as [loadErrorText].
String actionErrorText(AppLocalizations l10n, Object error) =>
    error is ServerFailure && error.message.trim().isNotEmpty ? error.message : loadErrorText(l10n, error);

/// Localized line for a rejected referral code (profile save), or null when [error] is not about the code.
String? referralErrorText(AppLocalizations l10n, Object error) {
  if (error is! AppFailure) return null;
  return switch (error.code) {
    'INVALID_REFERRAL_CODE' => l10n.obReferralInvalid,
    'SELF_REFERRAL' => l10n.obReferralSelf,
    'ALREADY_REFERRED' => l10n.obReferralAlreadyReferred,
    'ALREADY_ONBOARDED' => l10n.obReferralAlreadyOnboarded,
    _ => null,
  };
}

/// Localized line for the ride-action codes the pilot can fix on the spot (Arrived geofence), or null
/// when [error] is not one of them.
String? arrivedErrorText(AppLocalizations l10n, Object error) {
  if (error is! AppFailure) return null;
  return switch (error.code) {
    'PILOT_TOO_FAR_FROM_PICKUP' => l10n.errTooFarFromPickup,
    'LOCATION_UNAVAILABLE' => l10n.errLocationUnavailable,
    _ => null,
  };
}
