import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Prila Pilot'**
  String get appName;

  /// No description provided for @helloPilot.
  ///
  /// In en, this message translates to:
  /// **'Hello, Pilot'**
  String get helloPilot;

  /// No description provided for @continueCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueCta;

  /// No description provided for @phoneLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get phoneLoginTitle;

  /// No description provided for @phoneLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a one-time password'**
  String get phoneLoginSubtitle;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit mobile number'**
  String get phoneHint;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyOtp;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location & notifications'**
  String get permissionsTitle;

  /// No description provided for @permissionsBody.
  ///
  /// In en, this message translates to:
  /// **'Prila Pilot needs location while you are online to receive ride requests.'**
  String get permissionsBody;

  /// No description provided for @allowPermissions.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get allowPermissions;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get skipForNow;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll be right back'**
  String get maintenanceTitle;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateOptionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateOptionalTitle;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @requestTab.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestTab;

  /// No description provided for @earningTab.
  ///
  /// In en, this message translates to:
  /// **'My Earning'**
  String get earningTab;

  /// No description provided for @reviewTab.
  ///
  /// In en, this message translates to:
  /// **'My Review'**
  String get reviewTab;

  /// No description provided for @walletTab.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTab;

  /// No description provided for @youAreOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re Online'**
  String get youAreOnline;

  /// No description provided for @youAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re Offline'**
  String get youAreOffline;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @kycTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete KYC'**
  String get kycTitle;

  /// No description provided for @kycSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload required documents for review'**
  String get kycSubtitle;

  /// No description provided for @underReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get underReviewTitle;

  /// No description provided for @underReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Our team is checking your documents. You\'ll be notified when approved.'**
  String get underReviewBody;

  /// No description provided for @rejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'KYC rejected'**
  String get rejectedTitle;

  /// No description provided for @resubmit.
  ///
  /// In en, this message translates to:
  /// **'Resubmit'**
  String get resubmit;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @emptyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyGeneric;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @submitKyc.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get submitKyc;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleType;

  /// No description provided for @vehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get vehicleNumber;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @pilotAccount.
  ///
  /// In en, this message translates to:
  /// **'Pilot Account'**
  String get pilotAccount;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @activeRide.
  ///
  /// In en, this message translates to:
  /// **'Active ride'**
  String get activeRide;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @drop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get drop;

  /// No description provided for @fare.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get fare;

  /// No description provided for @iveArrived.
  ///
  /// In en, this message translates to:
  /// **'I\'ve arrived'**
  String get iveArrived;

  /// No description provided for @enterRideOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter ride OTP'**
  String get enterRideOtp;

  /// No description provided for @startTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTrip;

  /// No description provided for @completeTrip.
  ///
  /// In en, this message translates to:
  /// **'Complete & collect cash'**
  String get completeTrip;

  /// No description provided for @waitingOffers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for ride offers…'**
  String get waitingOffers;

  /// No description provided for @continueTrip.
  ///
  /// In en, this message translates to:
  /// **'Continue trip'**
  String get continueTrip;

  /// No description provided for @todaysEarnings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Earnings'**
  String get todaysEarnings;

  /// No description provided for @completedTrips.
  ///
  /// In en, this message translates to:
  /// **'Completed Trips'**
  String get completedTrips;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get rangeMonth;

  /// No description provided for @netEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net earnings'**
  String get netEarnings;

  /// No description provided for @platformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get platformFee;

  /// No description provided for @earningsChart.
  ///
  /// In en, this message translates to:
  /// **'Earnings chart'**
  String get earningsChart;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @fromReviews.
  ///
  /// In en, this message translates to:
  /// **'From reviews'**
  String get fromReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @withdrawableBalance.
  ///
  /// In en, this message translates to:
  /// **'Withdrawable balance'**
  String get withdrawableBalance;

  /// No description provided for @platformDues.
  ///
  /// In en, this message translates to:
  /// **'Platform dues'**
  String get platformDues;

  /// No description provided for @lifetimeNet.
  ///
  /// In en, this message translates to:
  /// **'Lifetime net'**
  String get lifetimeNet;

  /// No description provided for @requestPayout.
  ///
  /// In en, this message translates to:
  /// **'Request payout'**
  String get requestPayout;

  /// No description provided for @amountInr.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get amountInr;

  /// No description provided for @upiId.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get upiId;

  /// No description provided for @payoutHistory.
  ///
  /// In en, this message translates to:
  /// **'Payout history'**
  String get payoutHistory;

  /// No description provided for @payoutRequested.
  ///
  /// In en, this message translates to:
  /// **'Payout requested'**
  String get payoutRequested;

  /// Dialog title when a pilot tries to go online outside the zones. Body text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Outside service area'**
  String get outsideServiceAreaTitle;

  /// No description provided for @locationNeededToGoOnline.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to go online'**
  String get locationNeededToGoOnline;

  /// No description provided for @okGotIt.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okGotIt;

  /// No description provided for @goToPickup.
  ///
  /// In en, this message translates to:
  /// **'Go to pickup'**
  String get goToPickup;

  /// No description provided for @askRiderOtp.
  ///
  /// In en, this message translates to:
  /// **'Ask rider for OTP'**
  String get askRiderOtp;

  /// No description provided for @dropRider.
  ///
  /// In en, this message translates to:
  /// **'Drop the rider'**
  String get dropRider;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @distanceToPickup.
  ///
  /// In en, this message translates to:
  /// **'{distance} to pickup'**
  String distanceToPickup(String distance);

  /// No description provided for @tripDistance.
  ///
  /// In en, this message translates to:
  /// **'Trip {distance}'**
  String tripDistance(String distance);

  /// No description provided for @collectCash.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} cash'**
  String collectCash(String amount);

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @mapLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Map didn\'t load. Check internet and try again.'**
  String get mapLoadFailed;

  /// No description provided for @mapsAppMissing.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open maps. Install Google Maps and try again.'**
  String get mapsAppMissing;

  /// No description provided for @showWholeRoute.
  ///
  /// In en, this message translates to:
  /// **'Show whole route'**
  String get showWholeRoute;

  /// No description provided for @kycRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your documents were rejected by the Prila admin.'**
  String get kycRejectedBody;

  /// No description provided for @kycRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String kycRejectReason(String reason);

  /// No description provided for @kycContactAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Please contact admin.'**
  String get kycContactAdminHint;

  /// No description provided for @contactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Contact admin'**
  String get contactAdmin;

  /// No description provided for @reuploadDocuments.
  ///
  /// In en, this message translates to:
  /// **'Re-upload documents'**
  String get reuploadDocuments;

  /// No description provided for @kycSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent on {date}'**
  String kycSentOn(String date);

  /// No description provided for @uploadAgain.
  ///
  /// In en, this message translates to:
  /// **'Please upload again'**
  String get uploadAgain;

  /// No description provided for @docUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get docUploaded;

  /// No description provided for @docRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get docRequired;

  /// No description provided for @docOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get docOptional;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Check internet and try again.'**
  String get uploadFailed;

  /// No description provided for @kycPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your documents are under review. You can go online after Prila approves them.'**
  String get kycPendingMessage;

  /// No description provided for @kycIncompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete your documents to go online.'**
  String get kycIncompleteMessage;

  /// No description provided for @kycDocsMissing.
  ///
  /// In en, this message translates to:
  /// **'Please upload all required documents.'**
  String get kycDocsMissing;

  /// No description provided for @vehicleNumberHint.
  ///
  /// In en, this message translates to:
  /// **'As on RC, e.g. TS03AB1234'**
  String get vehicleNumberHint;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @vehicleBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get vehicleBike;

  /// No description provided for @vehicleAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get vehicleAuto;

  /// No description provided for @vehicleParcel.
  ///
  /// In en, this message translates to:
  /// **'Parcel'**
  String get vehicleParcel;

  /// No description provided for @vehicleLogistics.
  ///
  /// In en, this message translates to:
  /// **'Logistics'**
  String get vehicleLogistics;

  /// No description provided for @cancelRide.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get cancelRide;

  /// No description provided for @cancelRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you cancelling?'**
  String get cancelRideTitle;

  /// No description provided for @reasonVehicleProblem.
  ///
  /// In en, this message translates to:
  /// **'Vehicle problem'**
  String get reasonVehicleProblem;

  /// No description provided for @reasonPickupTooFar.
  ///
  /// In en, this message translates to:
  /// **'Pickup is too far'**
  String get reasonPickupTooFar;

  /// No description provided for @reasonRiderNotReachable.
  ///
  /// In en, this message translates to:
  /// **'Rider not reachable'**
  String get reasonRiderNotReachable;

  /// No description provided for @reasonPersonalEmergency.
  ///
  /// In en, this message translates to:
  /// **'Personal emergency'**
  String get reasonPersonalEmergency;

  /// No description provided for @reasonSenderRefused.
  ///
  /// In en, this message translates to:
  /// **'Sender refused to pay'**
  String get reasonSenderRefused;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @reasonOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us the reason'**
  String get reasonOtherHint;

  /// No description provided for @keepRide.
  ///
  /// In en, this message translates to:
  /// **'Keep ride'**
  String get keepRide;

  /// No description provided for @rideCancelledReassign.
  ///
  /// In en, this message translates to:
  /// **'Ride cancelled. We are finding the rider another pilot.'**
  String get rideCancelledReassign;

  /// No description provided for @parcelCancelled.
  ///
  /// In en, this message translates to:
  /// **'Parcel request cancelled'**
  String get parcelCancelled;

  /// No description provided for @tripStartedNoCancel.
  ///
  /// In en, this message translates to:
  /// **'The trip has started. Call Prila support to cancel it.'**
  String get tripStartedNoCancel;

  /// No description provided for @collectFromSender.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} cash from the sender before you start'**
  String collectFromSender(String amount);

  /// No description provided for @iCollectedAmount.
  ///
  /// In en, this message translates to:
  /// **'I collected {amount}'**
  String iCollectedAmount(String amount);

  /// No description provided for @collectFromReceiver.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} cash from the receiver'**
  String collectFromReceiver(String amount);

  /// No description provided for @paidAtPickup.
  ///
  /// In en, this message translates to:
  /// **'Paid at pickup'**
  String get paidAtPickup;

  /// No description provided for @receiverDidntPay.
  ///
  /// In en, this message translates to:
  /// **'Receiver didn\'t pay'**
  String get receiverDidntPay;

  /// No description provided for @receiverDidntPayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Complete the delivery without cash? Prila will follow up with the sender.'**
  String get receiverDidntPayConfirm;

  /// No description provided for @completeWithoutCash.
  ///
  /// In en, this message translates to:
  /// **'Complete without cash'**
  String get completeWithoutCash;

  /// No description provided for @completeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Complete delivery'**
  String get completeDelivery;

  /// No description provided for @callSender.
  ///
  /// In en, this message translates to:
  /// **'Call sender'**
  String get callSender;

  /// No description provided for @callFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the call. Try again.'**
  String get callFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
