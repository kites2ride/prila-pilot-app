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
  String get otpTitle => 'Enter the 4-digit code sent to';

  @override
  String get verifyOtp => 'Verify';

  @override
  String resendOtpInSeconds(String time) {
    return 'Resend code in $time';
  }

  @override
  String get resendOtp => 'Resend code';

  @override
  String get changePhoneNumber => 'Change';

  @override
  String get otpTooManyAttempts =>
      'Too many attempts. Please wait before requesting another OTP.';

  @override
  String get otpResent => 'New code sent';

  @override
  String get otpSendFailed => 'Couldn\'t send the OTP. Please try again.';

  @override
  String get otpInvalid => 'That OTP didn\'t work. Please check and try again.';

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
  String get pressBackAgainToExit => 'Press back again to exit';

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
  String get acceptRide => 'Accept Ride';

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
      'Used for Prila Shakthi matching. We confirm it from your ID.';

  @override
  String get obMale => 'Male';

  @override
  String get obFemale => 'Female';

  @override
  String get obOther => 'Other';

  @override
  String get obReferralLink => 'Have a referral code?';

  @override
  String get obReferralHint => 'Enter referral code';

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
  String get payoutStatusPaid => 'Paid';

  @override
  String get payoutStatusProcessing => 'Processing';

  @override
  String get payoutStatusPending => 'Pending';

  @override
  String get payoutStatusFailed => 'Failed';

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
  String get loginHelpTitle => 'Login help';

  @override
  String get helpNoOtpTitle => 'Not receiving OTP?';

  @override
  String get helpNoOtpBody =>
      'Check your signal, wait 30 seconds, and make sure SMS from unknown senders isn\'t blocked. Then tap Resend.';

  @override
  String get helpChangedNumberTitle => 'Changed your mobile number?';

  @override
  String get helpChangedNumberBody =>
      'Contact support so your existing KYC account can be updated to your new number.';

  @override
  String get helpNewPilotTitle => 'New to Prila Pilot?';

  @override
  String get helpNewPilotBody =>
      'After login, keep your Driving Licence, Vehicle RC and Aadhaar ready for KYC.';

  @override
  String get callSupport => 'Call Support';

  @override
  String get whatsappSupport => 'WhatsApp Support';

  @override
  String get whatsappSupportMessage =>
      'Hi Prila Support, I need help logging into the Pilot app';

  @override
  String get supportCallUnavailable =>
      'Couldn\'t open the dialer. Please call Prila support from your phone.';

  @override
  String get supportWhatsappUnavailable =>
      'WhatsApp isn\'t available on this phone. Try calling support instead.';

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
  String get kycActionNeeded =>
      'KYC action needed · Tap to re-upload rejected document';

  @override
  String get reuploadDocument => 'Re-upload Document';

  @override
  String get rejectionReasonLabel => 'Reason for rejection';

  @override
  String get defaultBlurryReason =>
      'Photo was unclear or blurry. Please upload a sharp, well-lit photo.';

  @override
  String get docSentForReview => 'Document uploaded · Sent for verification';

  @override
  String get docBadgeUnderReview => 'Under Review';

  @override
  String get docBadgeRejected => 'Rejected';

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

  @override
  String get rideAlertDndBanner => 'Allow Do Not Disturb override';

  @override
  String get rideAlertDndBannerHint =>
      'So ride requests can ring on Silent or Do Not Disturb';

  @override
  String get rideAlertDismiss => 'Dismiss';

  @override
  String get rideAlertLowVolumeBanner => 'Turn up the side volume button';

  @override
  String get rideAlertLowVolumeBannerHint =>
      'So incoming ride alerts are audible';

  @override
  String get offerExpired => 'Offer expired';

  @override
  String get rideTakenByOther => 'Ride taken by another pilot';

  @override
  String get locationPermissionTitle => 'Location permission needed';

  @override
  String get locationPermissionBody =>
      'Prila Pilot needs your location to show ride requests near you. Allow it in Settings to go online.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get errorOffline =>
      'No internet. Check your connection and try again.';

  @override
  String get errorLoadFailed =>
      'Couldn\'t load this right now. Please try again.';

  @override
  String get maintenanceFallback => 'Please try again shortly.';

  @override
  String earningsPill(String amount, int trips) {
    String _temp0 = intl.Intl.pluralLogic(
      trips,
      locale: localeName,
      other: '$trips trips',
      one: '1 trip',
    );
    return '$amount · $_temp0';
  }

  @override
  String get cashDuesLimitReached => 'Cash dues limit reached';

  @override
  String get recenterMap => 'Recenter map';

  @override
  String activeRideBanner(String status) {
    return 'ACTIVE RIDE · $status';
  }

  @override
  String get dutyOn => 'ON DUTY';

  @override
  String get dutyOff => 'OFF DUTY';

  @override
  String get goButton => 'GO';

  @override
  String get onlineFindingTrips => 'You\'re online · Finding trips';

  @override
  String get headingToPickup => 'Heading to pickup';

  @override
  String get headingToDrop => 'Heading to drop';

  @override
  String get waitingForRider => 'Waiting for rider';

  @override
  String get tagPolite => 'Polite';

  @override
  String get tagOnTime => 'On time';

  @override
  String get tagFriendly => 'Friendly';

  @override
  String get fareBreakdown => 'Fare breakdown';

  @override
  String get riderPays => 'Rider pays';

  @override
  String pickupLine(String distance, String eta) {
    return 'Pickup · $distance · $eta';
  }

  @override
  String dropLine(String distance, String eta) {
    return 'Drop · $distance · $eta';
  }

  @override
  String earningsPillToday(String amount, int trips) {
    String _temp0 = intl.Intl.pluralLogic(
      trips,
      locale: localeName,
      other: '$trips trips',
      one: '1 trip',
    );
    return 'Today · $amount · $_temp0';
  }

  @override
  String get shakthiBadge => 'Prila Shakthi';

  @override
  String get promoLabel => 'Promo';

  @override
  String welcomeBackName(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String reviewsRatedTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rated trips',
      one: '1 rated trip',
    );
    return 'Based on $_temp0';
  }

  @override
  String get reviewsRollingNote => 'Rolling average of your last 500 trips';

  @override
  String get reviewsComplimentsTitle => 'Rider compliments';

  @override
  String get reviewsComplimentsEmpty =>
      'Compliments from riders will show up here';

  @override
  String get reviewsRecentTitle => 'Recent feedback';

  @override
  String get reviewsRecentTrip => 'Recent trip';

  @override
  String rideDetailsTitle(String vehicle) {
    return '$vehicle Ride Details';
  }

  @override
  String get rideIdLabel => 'Ride ID';

  @override
  String get rideStatusCompleted => 'Completed';

  @override
  String get rideStatusCancelled => 'Cancelled';

  @override
  String get yourEarning => 'Your Earning';

  @override
  String rideDistanceTime(String km, String min) {
    return '$km km · $min min';
  }

  @override
  String get earnFactNoCommission => '₹0 Commission';

  @override
  String earnFactCommission(String percent) {
    return '$percent% platform fee';
  }

  @override
  String earnFactPerKm(String amount) {
    return '$amount per km earned';
  }

  @override
  String earnFactSurge(String amount) {
    return 'Surge received: $amount';
  }

  @override
  String earnFactBoost(String amount) {
    return 'Rider boost received: $amount';
  }

  @override
  String get earnFactCancelled => 'Cancellation fee for this trip';

  @override
  String get viewRateCard => 'View Rate Card';

  @override
  String get pickupDropInfo => 'Pickup and Drop info';

  @override
  String get pickupPoint => 'Pickup';

  @override
  String get dropPoint => 'Drop';

  @override
  String dropPointKm(String km) {
    return 'Drop $km km';
  }

  @override
  String get paymentInfo => 'Payment info';

  @override
  String get customerFare => 'Customer Fare';

  @override
  String get platformFeeCommission => 'Platform Fee / Commission';

  @override
  String get waitingCharge => 'Waiting charge';

  @override
  String get surgeCharge => 'Surge';

  @override
  String get riderBoost => 'Rider boost';

  @override
  String get totalEarning => 'Total Earning';

  @override
  String get rateCardTitle => 'Rate Card';

  @override
  String rateCardFor(String vehicle) {
    return '$vehicle rates used for this trip';
  }

  @override
  String get rateBaseFare => 'Base fare';

  @override
  String get ratePerKm => 'Per km';

  @override
  String get ratePerMin => 'Per minute';

  @override
  String get rateMinimumFare => 'Minimum fare';

  @override
  String get rateWaiting => 'Waiting charge';

  @override
  String rateWaitingOnTrip(String amount) {
    return '$amount on this trip';
  }

  @override
  String get rateWaitingNone => 'Added when you wait at pickup';

  @override
  String get ratePlatformFee => 'Platform fee';

  @override
  String ratePlatformFeePercent(String percent) {
    return '$percent% of the fare';
  }

  @override
  String get ratePlatformFeeNone => 'No platform fee on this trip';

  @override
  String get rateCardFootnote =>
      'Rates are the ones in force when this trip was booked. They can differ by city, vehicle and time.';

  @override
  String get rideNotFound => 'We couldn\'t load this trip.';

  @override
  String get supportTitle => 'Help & Support';

  @override
  String get supportChooseTopic => 'Choose a topic';

  @override
  String get supportRideBannerBody =>
      'Support will look at this trip when you contact them.';

  @override
  String get supportLiveHelp => 'Need live help?';

  @override
  String supportWhatsappRideMessage(String id) {
    return 'Hi Prila Support, I need help with Ride ID $id';
  }

  @override
  String get supportWhatsappPilotMessage =>
      'Hi Prila Support, I need help with the Pilot app';

  @override
  String get faqRegisterTitle => 'How to register & complete KYC';

  @override
  String get faqRegisterIntro =>
      'You can go online once Prila approves your documents.';

  @override
  String get faqRegisterStep1 =>
      'Sign in with your mobile number and enter the OTP.';

  @override
  String get faqRegisterStep2 => 'Add your name and choose your vehicle type.';

  @override
  String get faqRegisterStep3 =>
      'Upload each document on the KYC screen. Keep it flat, sharp and in good light.';

  @override
  String get faqRegisterStep4 =>
      'Add your payout details and submit for review. We will notify you when you are approved.';

  @override
  String get faqDocLicence => 'Driving licence (both sides)';

  @override
  String get faqDocRc => 'Vehicle RC';

  @override
  String get faqDocAadhaar => 'Aadhaar card (front and back)';

  @override
  String get faqDocSelfie => 'A clear selfie';

  @override
  String get faqDocVehicle => 'Vehicle photo with number plate visible';

  @override
  String get faqEarningsTitle => 'How earnings & cash dues work';

  @override
  String get faqEarningsIntro =>
      'Your Earnings tab shows every trip and what you kept.';

  @override
  String get faqEarningsStep1 =>
      'Online trips: the fare minus Prila\'s platform fee is added to your wallet.';

  @override
  String get faqEarningsStep2 =>
      'Cash trips: you collect the fare from the customer. The platform fee is added to your dues.';

  @override
  String get faqEarningsStep3 =>
      'Settle dues from Wallet before they reach the limit. Above the limit you cannot go online.';

  @override
  String get faqEarningsStep4 =>
      'Tap any trip in Earnings to see its fare, fee and total.';

  @override
  String get faqOtpTitle => 'Customer not reachable / OTP help';

  @override
  String get faqOtpIntro => 'Wait at the pickup point before you cancel.';

  @override
  String get faqOtpStep1 =>
      'Call the customer from the trip screen and tell them where you are.';

  @override
  String get faqOtpStep2 =>
      'Ask for the start OTP shown in the customer\'s app. Never start a trip without it.';

  @override
  String get faqOtpStep3 =>
      'If the OTP does not work, ask the customer to check they are on the latest trip.';

  @override
  String get faqOtpStep4 =>
      'If nobody comes after waiting, cancel the trip and choose \"Rider not reachable\".';

  @override
  String get faqIssueTitle => 'Report a fare or trip issue';

  @override
  String get faqIssueIntro =>
      'Share the Ride ID so support can find the trip quickly.';

  @override
  String get faqIssueStep1 =>
      'Open Earnings, tap the trip, then tap Help. The Ride ID is attached for you.';

  @override
  String get faqIssueStep2 =>
      'Tell us what went wrong: fare, distance, payment or the customer\'s behaviour.';

  @override
  String get faqIssueStep3 =>
      'Call or WhatsApp support from the buttons below.';

  @override
  String get faqIssueStep4 =>
      'Never share your password or OTP with anyone, including support.';

  @override
  String get faqDocsNeeded => 'Documents you need';

  @override
  String get faqSteps => 'Steps';

  @override
  String get faqWasHelpful => 'Was it helpful?';

  @override
  String get faqYes => 'Yes';

  @override
  String get faqNo => 'No';

  @override
  String get faqThanksYes => 'Thanks for letting us know.';

  @override
  String get faqThanksNo =>
      'Sorry about that. Call or message support and we will help.';

  @override
  String get moreHelpTopics => 'More help topics';

  @override
  String get mapsConsentTitle => 'Use Maps inside the Prila Pilot App';

  @override
  String get mapsConsentPoint1 =>
      'Directions open in your phone\'s maps app, with the route to your pickup or drop.';

  @override
  String get mapsConsentPoint2 =>
      'Your location is used only while you are online or on a trip.';

  @override
  String get mapsConsentPoint3 =>
      'You can stop this anytime from your phone\'s settings.';

  @override
  String get mapsConsentPrivacy =>
      'Prila shares your live location only with the customer on your active trip.';

  @override
  String get mapsConsentAgree => 'I Agree';

  @override
  String get notNow => 'Not now';

  @override
  String get permAllow => 'Allow';

  @override
  String get permCancel => 'Cancel';

  @override
  String get permLocationSheetTitle => 'Allow location access';

  @override
  String get permLocationSheetBody =>
      'Prila needs your location to show you nearby trips and guide you to the customer. You can turn it on in Settings.';

  @override
  String get obReferralClear => 'Clear referral code';

  @override
  String get obReferralApplied => 'Referral code applied';

  @override
  String get obReferralInvalid =>
      'This referral code isn\'t valid. Check it and try again.';

  @override
  String get obReferralSelf => 'You can\'t use your own referral code.';

  @override
  String get obReferralAlreadyOnboarded =>
      'Referral codes can only be added when you first sign up.';

  @override
  String get obReferralAlreadyReferred =>
      'You already have a referral code on your account.';

  @override
  String referReferredWith(String code) {
    return 'Referred with code $code';
  }

  @override
  String get referAndEarn => 'Refer & Earn';

  @override
  String referIntro(String amount, int rides) {
    String _temp0 = intl.Intl.pluralLogic(
      rides,
      locale: localeName,
      other: '$rides rides',
      one: '1 ride',
    );
    return 'Invite fellow pilots & earn $amount after they complete KYC and $_temp0';
  }

  @override
  String get referYourCode => 'Your referral code';

  @override
  String get referCopy => 'Copy Code';

  @override
  String get referCopied => 'Code copied';

  @override
  String get referShare => 'Share via WhatsApp';

  @override
  String get referShareFallback =>
      'Couldn\'t open WhatsApp. The message was copied, so you can paste it anywhere.';

  @override
  String get referStatInvited => 'Invited';

  @override
  String get referStatQualified => 'Qualified';

  @override
  String get referStatEarned => 'Earned';

  @override
  String get referInvitedTitle => 'Invited pilots';

  @override
  String get referEmptyTitle => 'No invitations yet';

  @override
  String get referEmptyBody =>
      'Share your code with fellow pilots to start earning.';

  @override
  String get referInvitedPilot => 'Invited pilot';

  @override
  String referProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total rides',
      one: '1 ride',
    );
    return '$done / $_temp0';
  }

  @override
  String get referStatusPending => 'In progress';

  @override
  String get referStatusQualified => 'Qualified';

  @override
  String get referStatusCredited => 'Reward paid';

  @override
  String get referStatusRejected => 'Not eligible';

  @override
  String get supportHelpline => 'Helpline';

  @override
  String supportHoursLine(String hours) {
    return 'Support hours: $hours';
  }

  @override
  String get supportRideIdLabel => 'Ride ID';

  @override
  String get supportWhatsappKycMessage =>
      'Hi Prila Support, I need help with my KYC documents';

  @override
  String get faqRidesTitle => 'Rides & dispatch';

  @override
  String get faqRidesIntro =>
      'How trip requests reach you and what to do on a trip.';

  @override
  String get faqRidesStep1 =>
      'Go online to get requests from customers near you. Only one request is shown at a time.';

  @override
  String get faqRidesStep2 =>
      'Accept quickly. If another pilot accepts first, the request disappears from your screen.';

  @override
  String get faqRidesStep3 =>
      'Follow the trip steps: reach pickup, tap Arrived, enter the customer\'s OTP, then drop and collect.';

  @override
  String get faqSafetyTitle => 'Safety';

  @override
  String get faqSafetyIntro => 'Your safety comes first on every trip.';

  @override
  String get faqSafetyStep1 =>
      'In an emergency tap SOS on the trip screen, then Emergency 112.';

  @override
  String get faqSafetyStep2 =>
      'If you feel unsafe, stop the vehicle in a safe place and call the Prila helpline.';

  @override
  String get faqSafetyStep3 =>
      'Never share your OTP or password with anyone, including support.';

  @override
  String get faqPhotosTitle => 'Document photo tips';

  @override
  String get faqPhotosIntro =>
      'Blurry or dark photos are the most common reason a document is sent back.';

  @override
  String get faqPhotosStep1 =>
      'Place the document flat on a plain surface in daylight or bright light.';

  @override
  String get faqPhotosStep2 =>
      'Hold the phone steady and wait for the text to look sharp before you capture.';

  @override
  String get faqPhotosStep3 =>
      'Avoid glare, shadows and fingers covering the corners. All four edges must be visible.';

  @override
  String get faqPhotosStep4 =>
      'If a document is sent back, open KYC, tap it and upload a new photo.';

  @override
  String get faqLostTitle => 'Lost item on a trip';

  @override
  String get faqLostIntro =>
      'Share the Ride ID so support can reach the customer for you.';

  @override
  String get faqLostStep1 =>
      'If a customer left something in your vehicle, keep it safe and do not hand it to anyone else.';

  @override
  String get faqLostStep2 =>
      'Call or WhatsApp support from the buttons below. The Ride ID is attached for you.';

  @override
  String get faqLostStep3 =>
      'Support will connect you with the customer to return the item.';

  @override
  String get activeHelpTitle => 'Trip help';

  @override
  String get activeHelpCustomerUnreachable => 'Customer unreachable';

  @override
  String get activeHelpCustomerUnreachableBody =>
      'Can\'t reach the customer at pickup. Choose a cancel reason.';

  @override
  String get callHelpline => 'Call Helpline';

  @override
  String get activeHelpHelplineBody => 'Talk to Prila support about this trip.';

  @override
  String get emergency112 => 'Emergency 112';

  @override
  String get emergency112Body => 'Police, ambulance or fire.';

  @override
  String waitFreeEndsIn(String time) {
    return 'Free wait ends in $time';
  }

  @override
  String waitBillable(String time, String rate) {
    return 'Billable wait $time · ₹$rate/min';
  }

  @override
  String get errTooFarFromPickup =>
      'Move within 150m of the pickup point to mark Arrived';

  @override
  String get errLocationUnavailable =>
      'Turn on location so we can confirm you are at the pickup';
}
