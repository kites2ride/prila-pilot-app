import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Help topics. Text-only: every string lives in the ARB files (EN + TE), nothing is fetched or illustrated.
enum FaqTopic {
  register(LucideIcons.userCheck),
  earnings(LucideIcons.wallet),
  otp(LucideIcons.phoneOff),
  issue(LucideIcons.receipt),
  rides(LucideIcons.route),
  safety(LucideIcons.shieldCheck),
  photos(LucideIcons.camera),
  lostItem(LucideIcons.packageSearch);

  const FaqTopic(this.icon);
  final IconData icon;

  /// Topics that show the "Ride ID" pill when help was opened from a trip.
  bool get usesRideId => this == FaqTopic.issue || this == FaqTopic.lostItem;

  /// Topics listed for each help context, most relevant first.
  static List<FaqTopic> forContext(HelpContext c) => switch (c) {
    KycHelp() => const [register, photos],
    RideHelp() => const [issue, lostItem, earnings, rides],
    PreLoginHelp() || GeneralHelp() || ActiveRideHelp() => const [earnings, rides, register, safety, otp, issue],
  };

  String title(AppLocalizations l) => switch (this) {
    register => l.faqRegisterTitle,
    earnings => l.faqEarningsTitle,
    otp => l.faqOtpTitle,
    issue => l.faqIssueTitle,
    rides => l.faqRidesTitle,
    safety => l.faqSafetyTitle,
    photos => l.faqPhotosTitle,
    lostItem => l.faqLostTitle,
  };

  String intro(AppLocalizations l) => switch (this) {
    register => l.faqRegisterIntro,
    earnings => l.faqEarningsIntro,
    otp => l.faqOtpIntro,
    issue => l.faqIssueIntro,
    rides => l.faqRidesIntro,
    safety => l.faqSafetyIntro,
    photos => l.faqPhotosIntro,
    lostItem => l.faqLostIntro,
  };

  List<String> steps(AppLocalizations l) => switch (this) {
    register => [l.faqRegisterStep1, l.faqRegisterStep2, l.faqRegisterStep3, l.faqRegisterStep4],
    earnings => [l.faqEarningsStep1, l.faqEarningsStep2, l.faqEarningsStep3, l.faqEarningsStep4],
    otp => [l.faqOtpStep1, l.faqOtpStep2, l.faqOtpStep3, l.faqOtpStep4],
    issue => [l.faqIssueStep1, l.faqIssueStep2, l.faqIssueStep3, l.faqIssueStep4],
    rides => [l.faqRidesStep1, l.faqRidesStep2, l.faqRidesStep3],
    safety => [l.faqSafetyStep1, l.faqSafetyStep2, l.faqSafetyStep3],
    photos => [l.faqPhotosStep1, l.faqPhotosStep2, l.faqPhotosStep3, l.faqPhotosStep4],
    lostItem => [l.faqLostStep1, l.faqLostStep2, l.faqLostStep3],
  };

  /// Required-documents checklist (registration only).
  List<String> docs(AppLocalizations l) => switch (this) {
    register => [l.faqDocLicence, l.faqDocRc, l.faqDocAadhaar, l.faqDocSelfie, l.faqDocVehicle],
    _ => const [],
  };
}
