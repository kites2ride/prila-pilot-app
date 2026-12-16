/// Where the pilot asked for help from. Every Help button in the app builds one of these and hands it to
/// `HelpRouter.open`, so there is exactly one place that decides what opens.
sealed class HelpContext {
  const HelpContext();

  /// Login screen, not signed in: OTP troubleshooting sheet + helpline.
  const factory HelpContext.preLogin() = PreLoginHelp;

  /// Account tab and anywhere without a specific subject.
  const factory HelpContext.general() = GeneralHelp;

  /// Onboarding details, KYC hub, rejected KYC: documents and photo rules.
  const factory HelpContext.kyc() = KycHelp;

  /// A finished trip (ride details): trip, fare and lost-item topics, with the Ride ID attached.
  const factory HelpContext.ride(String rideId) = RideHelp;

  /// Live trip (SOS / Safety): compact action sheet, no articles.
  const factory HelpContext.activeRide(String rideId) = ActiveRideHelp;
}

final class PreLoginHelp extends HelpContext {
  const PreLoginHelp();
}

final class GeneralHelp extends HelpContext {
  const GeneralHelp();
}

final class KycHelp extends HelpContext {
  const KycHelp();
}

final class RideHelp extends HelpContext {
  const RideHelp(this.rideId);
  final String rideId;
}

final class ActiveRideHelp extends HelpContext {
  const ActiveRideHelp(this.rideId);
  final String rideId;
}
