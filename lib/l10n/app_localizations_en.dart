// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Prila Pilot';

  @override
  String get helloPilot => 'Hello, Pilot';

  @override
  String get continueCta => 'Continue';

  @override
  String get phoneLoginTitle => 'Enter your phone number';

  @override
  String get phoneLoginSubtitle => 'We\'ll send a one-time password';

  @override
  String get phoneHint => '10-digit mobile number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpTitle => 'Enter OTP';

  @override
  String otpSubtitle(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get verifyOtp => 'Verify';

  @override
  String get permissionsTitle => 'Allow location & notifications';

  @override
  String get permissionsBody =>
      'Prila Pilot needs location while you are online to receive ride requests.';

  @override
  String get allowPermissions => 'Allow access';

  @override
  String get skipForNow => 'Not now';

  @override
  String get maintenanceTitle => 'We\'ll be right back';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateOptionalTitle => 'Update available';

  @override
  String get updateNow => 'Update now';

  @override
  String get later => 'Later';

  @override
  String get requestTab => 'Request';

  @override
  String get earningTab => 'My Earning';

  @override
  String get reviewTab => 'My Review';

  @override
  String get walletTab => 'Wallet';

  @override
  String get youAreOnline => 'You\'re Online';

  @override
  String get youAreOffline => 'You\'re Offline';

  @override
  String get accept => 'Accept';

  @override
  String get skip => 'Skip';

  @override
  String get kycTitle => 'Complete KYC';

  @override
  String get kycSubtitle => 'Upload required documents for review';

  @override
  String get underReviewTitle => 'Under review';

  @override
  String get underReviewBody =>
      'Our team is checking your documents. You\'ll be notified when approved.';

  @override
  String get rejectedTitle => 'KYC rejected';

  @override
  String get resubmit => 'Resubmit';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get logOut => 'Log Out';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get retry => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get emptyGeneric => 'Nothing here yet';

  @override
  String get upload => 'Upload';

  @override
  String get submitKyc => 'Submit for review';

  @override
  String get vehicleType => 'Vehicle type';

  @override
  String get vehicleNumber => 'Vehicle number';

  @override
  String get nameHint => 'Your name';

  @override
  String get save => 'Save';

  @override
  String get pilotAccount => 'Pilot Account';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get activeRide => 'Active ride';

  @override
  String get pickup => 'Pickup';

  @override
  String get drop => 'Drop';

  @override
  String get fare => 'Fare';

  @override
  String get iveArrived => 'I\'ve arrived';

  @override
  String get enterRideOtp => 'Enter ride OTP';

  @override
  String get startTrip => 'Start trip';

  @override
  String get completeTrip => 'Complete & collect cash';

  @override
  String get waitingOffers => 'Waiting for ride offers…';

  @override
  String get continueTrip => 'Continue trip';

  @override
  String get todaysEarnings => 'Today\'s Earnings';

  @override
  String get completedTrips => 'Completed Trips';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeWeek => 'Week';

  @override
  String get rangeMonth => 'Month';

  @override
  String get netEarnings => 'Net earnings';

  @override
  String get platformFee => 'Platform fee';

  @override
  String get earningsChart => 'Earnings chart';

  @override
  String get transactions => 'Transactions';

  @override
  String get fromReviews => 'From reviews';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get withdrawableBalance => 'Withdrawable balance';

  @override
  String get platformDues => 'Platform dues';

  @override
  String get lifetimeNet => 'Lifetime net';

  @override
  String get requestPayout => 'Request payout';

  @override
  String get amountInr => 'Amount (₹)';

  @override
  String get upiId => 'UPI ID';

  @override
  String get payoutHistory => 'Payout history';

  @override
  String get payoutRequested => 'Payout requested';

  @override
  String get outsideServiceAreaTitle => 'Outside service area';

  @override
  String get locationNeededToGoOnline => 'Turn on location to go online';

  @override
  String get okGotIt => 'OK';

  @override
  String get goToPickup => 'Go to pickup';

  @override
  String get askRiderOtp => 'Ask rider for OTP';

  @override
  String get dropRider => 'Drop the rider';

  @override
  String get navigate => 'Navigate';

  @override
  String distanceToPickup(String distance) {
    return '$distance to pickup';
  }

  @override
  String tripDistance(String distance) {
    return 'Trip $distance';
  }

  @override
  String collectCash(String amount) {
    return 'Collect $amount cash';
  }

  @override
  String get cash => 'Cash';

  @override
  String get mapLoadFailed => 'Map didn\'t load. Check internet and try again.';

  @override
  String get mapsAppMissing =>
      'Couldn\'t open maps. Install Google Maps and try again.';

  @override
  String get showWholeRoute => 'Show whole route';

  @override
  String get kycRejectedBody =>
      'Your documents were rejected by the Prila admin.';

  @override
  String kycRejectReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get kycContactAdminHint => 'Please contact admin.';

  @override
  String get contactAdmin => 'Contact admin';

  @override
  String get reuploadDocuments => 'Re-upload documents';

  @override
  String kycSentOn(String date) {
    return 'Sent on $date';
  }

  @override
  String get uploadAgain => 'Please upload again';

  @override
  String get docUploaded => 'Uploaded';

  @override
  String get docRequired => 'Required';

  @override
  String get docOptional => 'Optional';

  @override
  String get uploadFailed => 'Upload failed. Check internet and try again.';

  @override
  String get kycPendingMessage =>
      'Your documents are under review. You can go online after Prila approves them.';

  @override
  String get kycIncompleteMessage => 'Complete your documents to go online.';

  @override
  String get kycDocsMissing => 'Please upload all required documents.';

  @override
  String get vehicleNumberHint => 'As on RC, e.g. TS03AB1234';

  @override
  String get checkAgain => 'Check again';

  @override
  String get vehicleBike => 'Bike';

  @override
  String get vehicleAuto => 'Auto';

  @override
  String get vehicleParcel => 'Parcel';

  @override
  String get vehicleLogistics => 'Logistics';

  @override
  String get cancelRide => 'Cancel ride';

  @override
  String get cancelRideTitle => 'Why are you cancelling?';

  @override
  String get reasonVehicleProblem => 'Vehicle problem';

  @override
  String get reasonPickupTooFar => 'Pickup is too far';

  @override
  String get reasonRiderNotReachable => 'Rider not reachable';

  @override
  String get reasonPersonalEmergency => 'Personal emergency';

  @override
  String get reasonSenderRefused => 'Sender refused to pay';

  @override
  String get reasonOther => 'Other';

  @override
  String get reasonOtherHint => 'Tell us the reason';

  @override
  String get keepRide => 'Keep ride';

  @override
  String get rideCancelledReassign =>
      'Ride cancelled. We are finding the rider another pilot.';

  @override
  String get parcelCancelled => 'Parcel request cancelled';

  @override
  String get tripStartedNoCancel =>
      'The trip has started. Call Prila support to cancel it.';

  @override
  String collectFromSender(String amount) {
    return 'Collect $amount cash from the sender before you start';
  }

  @override
  String iCollectedAmount(String amount) {
    return 'I collected $amount';
  }

  @override
  String collectFromReceiver(String amount) {
    return 'Collect $amount cash from the receiver';
  }

  @override
  String get paidAtPickup => 'Paid at pickup';

  @override
  String get receiverDidntPay => 'Receiver didn\'t pay';

  @override
  String get receiverDidntPayConfirm =>
      'Complete the delivery without cash? Prila will follow up with the sender.';

  @override
  String get completeWithoutCash => 'Complete without cash';

  @override
  String get completeDelivery => 'Complete delivery';

  @override
  String get callSender => 'Call sender';

  @override
  String get callFailed => 'Couldn\'t start the call. Try again.';
}
