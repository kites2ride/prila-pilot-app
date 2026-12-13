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
  String get phoneLoginSubtitle => 'We\'ll send a verification code via SMS';

  @override
  String get phoneHint => 'Enter 10-digit mobile number';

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
  String get requestTab => 'Requests';

  @override
  String get earningTab => 'Earnings';

  @override
  String get reviewTab => 'Reviews';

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
  String get obLangTitle => 'Choose your language';

  @override
  String get obContinue => 'Continue';

  @override
  String get obDetailsTitle => 'Your details';

  @override
  String get obCity => 'Operating city';

  @override
  String get obVehicle => 'Vehicle / service';

  @override
  String get obFullName => 'Full name';

  @override
  String get obFullNameNote =>
      'Enter exact name as on Aadhaar / Driving Licence';

  @override
  String get obDob => 'Date of birth';

  @override
  String get obDobNote => 'You must be 18 or older';

  @override
  String get obGender => 'Gender';

  @override
  String get obGenderNote =>
      'Used for Prila Shakti matching. We confirm it from your ID.';

  @override
  String get obMale => 'Male';

  @override
  String get obFemale => 'Female';

  @override
  String get obOther => 'Other';

  @override
  String get obReferralLink => 'Have a referral code?';

  @override
  String get obReferralHint => 'Referral code (optional)';

  @override
  String get obHubTitle => 'Your documents';

  @override
  String get obHubSub =>
      'Finish each item. Your progress is saved automatically.';

  @override
  String get obPillPending => 'Pending';

  @override
  String get obPillSaved => 'Saved';

  @override
  String get obPillInReview => 'In review';

  @override
  String get obPillApproved => 'Approved';

  @override
  String get obPillAction => 'Action needed';

  @override
  String get obOptional => 'Optional';

  @override
  String get obPayoutTitle => 'Payout setup';

  @override
  String get obPayoutSub => 'Optional now. You can add it later in Earnings.';

  @override
  String get obPayoutAdded => 'Added';

  @override
  String get obSubmit => 'Submit for verification';

  @override
  String get obSubmitHint => 'Finish all required documents to continue';

  @override
  String get obTakePhoto => 'Take photo';

  @override
  String get obFromGallery => 'Choose from gallery';

  @override
  String get obFront => 'Front';

  @override
  String get obBack => 'Back';

  @override
  String get obRetake => 'Retake';

  @override
  String get obSaveDoc => 'Save document';

  @override
  String get obSaving => 'Saving…';

  @override
  String obSentBack(String reason) {
    return 'Sent back: $reason';
  }

  @override
  String get obRulesTitle => 'Quick rules';

  @override
  String get obRule1 => 'Carry 2 helmets for Bike rides';

  @override
  String get obRule2 => 'Never ask riders to cancel and pay offline';

  @override
  String get obRule3 => 'Start rides only after entering the customer OTP';

  @override
  String get obRule4 => 'Drive only the vehicle you registered';

  @override
  String get obAgree => 'I agree to follow these rules';

  @override
  String get obBank => 'Bank account';

  @override
  String get obUpi => 'UPI';

  @override
  String get obHolder => 'Account holder name';

  @override
  String get obAccount => 'Account number';

  @override
  String get obAccountConfirm => 'Re-enter account number';

  @override
  String get obIfsc => 'IFSC code';

  @override
  String get obUpiId => 'UPI ID';

  @override
  String get obPayoutSave => 'Save payout details';

  @override
  String get obPayoutSaved => 'Payout details saved';

  @override
  String obPayoutOnFile(String summary) {
    return 'On file: $summary';
  }

  @override
  String get obTrackerTitle => 'Under verification';

  @override
  String get obTrackerSub =>
      'Usually takes 24 hours. You can go online once approved.';

  @override
  String obReupload(String doc) {
    return 'Re-upload $doc';
  }

  @override
  String get rideCancelledByRider => 'Ride was cancelled by the rider';

  @override
  String get obDocUnavailable =>
      'This document is not needed for your vehicle.';

  @override
  String get obUploadPartial =>
      'One photo did not upload. Tap Save again to retry just that one.';

  @override
  String get youEarn => 'You earn';

  @override
  String afterPlatformFee(String fare) {
    return 'After platform fee · rider pays $fare';
  }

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
  String get waitingOffers => 'Waiting for nearby requests';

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
  String get netEarnings => 'Net Earnings';

  @override
  String get platformFee => 'Platform Fee';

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
    return '$distance trip';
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
  String get reasonMalePassengerShakthi => 'Male passenger on Shakthi booking';

  @override
  String get reasonNoPenalty => 'No penalty';

  @override
  String get reasonOther => 'Other';

  @override
  String get shakthiOnlyModeTitle => 'Shakthi-Only Mode';

  @override
  String get shakthiOnlyModeSubtitle =>
      'Receive rides only from women passengers';

  @override
  String get shakthiDaytimeParcels => 'Allow daytime parcels (6 AM – 7 PM)';

  @override
  String get safetyPausedBanner =>
      'Account paused pending safety verification. Contact support.';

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

  @override
  String get goOnlineHint => 'Go online to receive ride requests';

  @override
  String get upi => 'UPI';

  @override
  String get call => 'Call';

  @override
  String get riderFallback => 'Prila Rider';

  @override
  String get helpLabel => 'Help';

  @override
  String get helpMessage => 'Trouble signing in? Contact Prila support.';

  @override
  String get consentPrefix =>
      'By continuing, you confirm you are 18+ and agree to our ';

  @override
  String get termsLink => 'Terms & Conditions';

  @override
  String get consentAnd => ' and ';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String get consentSuffix => '.';

  @override
  String get resumeTrip => 'Resume trip →';

  @override
  String get statusHeadingToPickup => 'Heading to pickup';

  @override
  String get statusArrivedAskOtp => 'Arrived at pickup • Ask rider for OTP';

  @override
  String get statusTripInProgress => 'Trip in progress';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get noTransactionsHint => 'Completed trip payouts will appear here';

  @override
  String get txTripEarnings => 'Trip earnings';

  @override
  String get txCommission => 'Platform commission';

  @override
  String get txPlatformFee => 'Platform fee';

  @override
  String get txCashCollected => 'Cash collected';

  @override
  String get txIncentive => 'Incentive bonus';

  @override
  String get txPayout => 'Payout';

  @override
  String get txDuesSettled => 'Dues settled';

  @override
  String get txCancellationFee => 'Cancellation fee';

  @override
  String get txAdjustment => 'Adjustment';

  @override
  String get txCashTrip => 'Cash trip';

  @override
  String get txOnlineTrip => 'Online trip';

  @override
  String get slideToAccept => 'Slide to Accept';

  @override
  String get slideToArrive => 'Slide to Arrive';

  @override
  String get slideToComplete => 'Slide to Complete Ride';

  @override
  String get estEarning => 'Est. earning';

  @override
  String collectCashBig(String amount) {
    return 'Collect $amount Cash';
  }

  @override
  String get tripCompleteTitle => 'Trip complete';

  @override
  String promoApplied(String amount) {
    return 'Promo applied: $amount off. Collect only the amount shown.';
  }

  @override
  String get rateRider => 'Rate your rider';

  @override
  String get cashCollectedDone => 'Cash Collected • Done';

  @override
  String get doneCta => 'Done';

  @override
  String etaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sos => 'SOS';

  @override
  String get avgPerDay => 'Avg / day';

  @override
  String get bestDay => 'Best day';

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String reviewsBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return 'Based on $_temp0';
  }

  @override
  String get reviewTagPolite => 'Polite';

  @override
  String get reviewTagSafe => 'Safe driving';

  @override
  String get reviewTagOnTime => 'On time';

  @override
  String get reviewTagClean => 'Clean vehicle';

  @override
  String get reviewTagKnewRoute => 'Knew the route';

  @override
  String get reviewTagRude => 'Rude';

  @override
  String get reviewTagUnsafe => 'Unsafe driving';

  @override
  String get reviewTagExtraMoney => 'Asked extra money';

  @override
  String get reviewTagLate => 'Late';

  @override
  String get reviewTagDirty => 'Dirty vehicle';

  @override
  String get reviewTagWrongRoute => 'Wrong route';

  @override
  String get yourVehicle => 'Your vehicle';

  @override
  String get kycApprovedBadge => 'KYC Approved';

  @override
  String get kycInReviewBadge => 'KYC in review';

  @override
  String get kycRejectedBadge => 'KYC rejected';

  @override
  String cashDuesAmount(String amount) {
    return 'Cash dues $amount';
  }

  @override
  String get noCashDues => 'No cash dues';

  @override
  String get kycAndDocuments => 'KYC & Documents';

  @override
  String get payoutBankDetails => 'Payout & bank details';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get payoutNotSet => 'Not set up yet';

  @override
  String get gpsOffGraceTitle => 'Location is off';

  @override
  String get gpsOffGraceBody =>
      'Turn on GPS within 45 seconds or you will be set Offline.';

  @override
  String get gpsAutoOfflineTitle => 'You are now Offline';

  @override
  String get gpsAutoOfflineBody =>
      'You were switched Offline because GPS was turned off.';

  @override
  String get gpsActiveRideTitle => 'Active trip: GPS is off';

  @override
  String get gpsActiveRideBody =>
      'Turn on location to keep sharing your trip route.';

  @override
  String get gpsBannerGrace => 'GPS is off · you will go Offline soon';

  @override
  String get gpsBannerActiveRide =>
      'GPS is off · riders cannot see your trip route';

  @override
  String get turnOnGps => 'Turn on GPS';

  @override
  String get gpsNeededPromptTitle => 'GPS is off';

  @override
  String get gpsNeededPromptBody =>
      'Turn on GPS to go Online and receive rides.';
}
