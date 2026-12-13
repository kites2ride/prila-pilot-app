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
  /// **'We\'ll send a verification code via SMS'**
  String get phoneLoginSubtitle;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit mobile number'**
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
  /// **'Requests'**
  String get requestTab;

  /// No description provided for @earningTab.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningTab;

  /// No description provided for @reviewTab.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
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

  /// No description provided for @obLangTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get obLangTitle;

  /// No description provided for @obContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get obContinue;

  /// No description provided for @obDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get obDetailsTitle;

  /// No description provided for @obCity.
  ///
  /// In en, this message translates to:
  /// **'Operating city'**
  String get obCity;

  /// No description provided for @obVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle / service'**
  String get obVehicle;

  /// No description provided for @obFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get obFullName;

  /// No description provided for @obFullNameNote.
  ///
  /// In en, this message translates to:
  /// **'Enter exact name as on Aadhaar / Driving Licence'**
  String get obFullNameNote;

  /// No description provided for @obDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get obDob;

  /// No description provided for @obDobNote.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older'**
  String get obDobNote;

  /// No description provided for @obGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get obGender;

  /// No description provided for @obGenderNote.
  ///
  /// In en, this message translates to:
  /// **'Used for Prila Shakti matching. We confirm it from your ID.'**
  String get obGenderNote;

  /// No description provided for @obMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get obMale;

  /// No description provided for @obFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get obFemale;

  /// No description provided for @obOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get obOther;

  /// No description provided for @obReferralLink.
  ///
  /// In en, this message translates to:
  /// **'Have a referral code?'**
  String get obReferralLink;

  /// No description provided for @obReferralHint.
  ///
  /// In en, this message translates to:
  /// **'Referral code (optional)'**
  String get obReferralHint;

  /// No description provided for @obHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Your documents'**
  String get obHubTitle;

  /// No description provided for @obHubSub.
  ///
  /// In en, this message translates to:
  /// **'Finish each item. Your progress is saved automatically.'**
  String get obHubSub;

  /// No description provided for @obPillPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get obPillPending;

  /// No description provided for @obPillSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get obPillSaved;

  /// No description provided for @obPillInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get obPillInReview;

  /// No description provided for @obPillApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get obPillApproved;

  /// No description provided for @obPillAction.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get obPillAction;

  /// No description provided for @obOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get obOptional;

  /// No description provided for @obPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Payout setup'**
  String get obPayoutTitle;

  /// No description provided for @obPayoutSub.
  ///
  /// In en, this message translates to:
  /// **'Optional now. You can add it later in Earnings.'**
  String get obPayoutSub;

  /// No description provided for @obPayoutAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get obPayoutAdded;

  /// No description provided for @obSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get obSubmit;

  /// No description provided for @obSubmitHint.
  ///
  /// In en, this message translates to:
  /// **'Finish all required documents to continue'**
  String get obSubmitHint;

  /// No description provided for @obTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get obTakePhoto;

  /// No description provided for @obFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get obFromGallery;

  /// No description provided for @obFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get obFront;

  /// No description provided for @obBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get obBack;

  /// No description provided for @obRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get obRetake;

  /// No description provided for @obSaveDoc.
  ///
  /// In en, this message translates to:
  /// **'Save document'**
  String get obSaveDoc;

  /// No description provided for @obSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get obSaving;

  /// No description provided for @obSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back: {reason}'**
  String obSentBack(String reason);

  /// No description provided for @obRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick rules'**
  String get obRulesTitle;

  /// No description provided for @obRule1.
  ///
  /// In en, this message translates to:
  /// **'Carry 2 helmets for Bike rides'**
  String get obRule1;

  /// No description provided for @obRule2.
  ///
  /// In en, this message translates to:
  /// **'Never ask riders to cancel and pay offline'**
  String get obRule2;

  /// No description provided for @obRule3.
  ///
  /// In en, this message translates to:
  /// **'Start rides only after entering the customer OTP'**
  String get obRule3;

  /// No description provided for @obRule4.
  ///
  /// In en, this message translates to:
  /// **'Drive only the vehicle you registered'**
  String get obRule4;

  /// No description provided for @obAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to follow these rules'**
  String get obAgree;

  /// No description provided for @obBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get obBank;

  /// No description provided for @obUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get obUpi;

  /// No description provided for @obHolder.
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get obHolder;

  /// No description provided for @obAccount.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get obAccount;

  /// No description provided for @obAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Re-enter account number'**
  String get obAccountConfirm;

  /// No description provided for @obIfsc.
  ///
  /// In en, this message translates to:
  /// **'IFSC code'**
  String get obIfsc;

  /// No description provided for @obUpiId.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get obUpiId;

  /// No description provided for @obPayoutSave.
  ///
  /// In en, this message translates to:
  /// **'Save payout details'**
  String get obPayoutSave;

  /// No description provided for @obPayoutSaved.
  ///
  /// In en, this message translates to:
  /// **'Payout details saved'**
  String get obPayoutSaved;

  /// No description provided for @obPayoutOnFile.
  ///
  /// In en, this message translates to:
  /// **'On file: {summary}'**
  String obPayoutOnFile(String summary);

  /// No description provided for @obTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Under verification'**
  String get obTrackerTitle;

  /// No description provided for @obTrackerSub.
  ///
  /// In en, this message translates to:
  /// **'Usually takes 24 hours. You can go online once approved.'**
  String get obTrackerSub;

  /// No description provided for @obReupload.
  ///
  /// In en, this message translates to:
  /// **'Re-upload {doc}'**
  String obReupload(String doc);

  /// No description provided for @rideCancelledByRider.
  ///
  /// In en, this message translates to:
  /// **'Ride was cancelled by the rider'**
  String get rideCancelledByRider;

  /// No description provided for @obDocUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This document is not needed for your vehicle.'**
  String get obDocUnavailable;

  /// No description provided for @obUploadPartial.
  ///
  /// In en, this message translates to:
  /// **'One photo did not upload. Tap Save again to retry just that one.'**
  String get obUploadPartial;

  /// No description provided for @youEarn.
  ///
  /// In en, this message translates to:
  /// **'You earn'**
  String get youEarn;

  /// No description provided for @afterPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'After platform fee · rider pays {fare}'**
  String afterPlatformFee(String fare);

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
  /// **'Waiting for nearby requests'**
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
  /// **'Net Earnings'**
  String get netEarnings;

  /// No description provided for @platformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform Fee'**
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
  /// **'{distance} trip'**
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

  /// No description provided for @reasonMalePassengerShakthi.
  ///
  /// In en, this message translates to:
  /// **'Male passenger on Shakthi booking'**
  String get reasonMalePassengerShakthi;

  /// No description provided for @reasonNoPenalty.
  ///
  /// In en, this message translates to:
  /// **'No penalty'**
  String get reasonNoPenalty;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @shakthiOnlyModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shakthi-Only Mode'**
  String get shakthiOnlyModeTitle;

  /// No description provided for @shakthiOnlyModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive rides only from women passengers'**
  String get shakthiOnlyModeSubtitle;

  /// No description provided for @shakthiDaytimeParcels.
  ///
  /// In en, this message translates to:
  /// **'Allow daytime parcels (6 AM – 7 PM)'**
  String get shakthiDaytimeParcels;

  /// No description provided for @safetyPausedBanner.
  ///
  /// In en, this message translates to:
  /// **'Account paused pending safety verification. Contact support.'**
  String get safetyPausedBanner;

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

  /// No description provided for @goOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Go online to receive ride requests'**
  String get goOnlineHint;

  /// No description provided for @upi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get upi;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @riderFallback.
  ///
  /// In en, this message translates to:
  /// **'Prila Rider'**
  String get riderFallback;

  /// No description provided for @helpLabel.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpLabel;

  /// No description provided for @helpMessage.
  ///
  /// In en, this message translates to:
  /// **'Trouble signing in? Contact Prila support.'**
  String get helpMessage;

  /// No description provided for @consentPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you confirm you are 18+ and agree to our '**
  String get consentPrefix;

  /// No description provided for @termsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsLink;

  /// No description provided for @consentAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get consentAnd;

  /// No description provided for @privacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyLink;

  /// No description provided for @consentSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get consentSuffix;

  /// No description provided for @resumeTrip.
  ///
  /// In en, this message translates to:
  /// **'Resume trip →'**
  String get resumeTrip;

  /// No description provided for @statusHeadingToPickup.
  ///
  /// In en, this message translates to:
  /// **'Heading to pickup'**
  String get statusHeadingToPickup;

  /// No description provided for @statusArrivedAskOtp.
  ///
  /// In en, this message translates to:
  /// **'Arrived at pickup • Ask rider for OTP'**
  String get statusArrivedAskOtp;

  /// No description provided for @statusTripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip in progress'**
  String get statusTripInProgress;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @noTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Completed trip payouts will appear here'**
  String get noTransactionsHint;

  /// No description provided for @txTripEarnings.
  ///
  /// In en, this message translates to:
  /// **'Trip earnings'**
  String get txTripEarnings;

  /// No description provided for @txCommission.
  ///
  /// In en, this message translates to:
  /// **'Platform commission'**
  String get txCommission;

  /// No description provided for @txPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get txPlatformFee;

  /// No description provided for @txCashCollected.
  ///
  /// In en, this message translates to:
  /// **'Cash collected'**
  String get txCashCollected;

  /// No description provided for @txIncentive.
  ///
  /// In en, this message translates to:
  /// **'Incentive bonus'**
  String get txIncentive;

  /// No description provided for @txPayout.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get txPayout;

  /// No description provided for @txDuesSettled.
  ///
  /// In en, this message translates to:
  /// **'Dues settled'**
  String get txDuesSettled;

  /// No description provided for @txCancellationFee.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee'**
  String get txCancellationFee;

  /// No description provided for @txAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get txAdjustment;

  /// No description provided for @txCashTrip.
  ///
  /// In en, this message translates to:
  /// **'Cash trip'**
  String get txCashTrip;

  /// No description provided for @txOnlineTrip.
  ///
  /// In en, this message translates to:
  /// **'Online trip'**
  String get txOnlineTrip;

  /// No description provided for @slideToAccept.
  ///
  /// In en, this message translates to:
  /// **'Slide to Accept'**
  String get slideToAccept;

  /// No description provided for @slideToArrive.
  ///
  /// In en, this message translates to:
  /// **'Slide to Arrive'**
  String get slideToArrive;

  /// No description provided for @slideToComplete.
  ///
  /// In en, this message translates to:
  /// **'Slide to Complete Ride'**
  String get slideToComplete;

  /// No description provided for @estEarning.
  ///
  /// In en, this message translates to:
  /// **'Est. earning'**
  String get estEarning;

  /// No description provided for @collectCashBig.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} Cash'**
  String collectCashBig(String amount);

  /// No description provided for @tripCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip complete'**
  String get tripCompleteTitle;

  /// No description provided for @promoApplied.
  ///
  /// In en, this message translates to:
  /// **'Promo applied: {amount} off. Collect only the amount shown.'**
  String promoApplied(String amount);

  /// No description provided for @rateRider.
  ///
  /// In en, this message translates to:
  /// **'Rate your rider'**
  String get rateRider;

  /// No description provided for @cashCollectedDone.
  ///
  /// In en, this message translates to:
  /// **'Cash Collected • Done'**
  String get cashCollectedDone;

  /// No description provided for @doneCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneCta;

  /// No description provided for @etaMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String etaMinutes(int minutes);

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @avgPerDay.
  ///
  /// In en, this message translates to:
  /// **'Avg / day'**
  String get avgPerDay;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @reviewsBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on {count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsBasedOn(int count);

  /// No description provided for @reviewTagPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite'**
  String get reviewTagPolite;

  /// No description provided for @reviewTagSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe driving'**
  String get reviewTagSafe;

  /// No description provided for @reviewTagOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get reviewTagOnTime;

  /// No description provided for @reviewTagClean.
  ///
  /// In en, this message translates to:
  /// **'Clean vehicle'**
  String get reviewTagClean;

  /// No description provided for @reviewTagKnewRoute.
  ///
  /// In en, this message translates to:
  /// **'Knew the route'**
  String get reviewTagKnewRoute;

  /// No description provided for @reviewTagRude.
  ///
  /// In en, this message translates to:
  /// **'Rude'**
  String get reviewTagRude;

  /// No description provided for @reviewTagUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Unsafe driving'**
  String get reviewTagUnsafe;

  /// No description provided for @reviewTagExtraMoney.
  ///
  /// In en, this message translates to:
  /// **'Asked extra money'**
  String get reviewTagExtraMoney;

  /// No description provided for @reviewTagLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get reviewTagLate;

  /// No description provided for @reviewTagDirty.
  ///
  /// In en, this message translates to:
  /// **'Dirty vehicle'**
  String get reviewTagDirty;

  /// No description provided for @reviewTagWrongRoute.
  ///
  /// In en, this message translates to:
  /// **'Wrong route'**
  String get reviewTagWrongRoute;

  /// No description provided for @yourVehicle.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle'**
  String get yourVehicle;

  /// No description provided for @kycApprovedBadge.
  ///
  /// In en, this message translates to:
  /// **'KYC Approved'**
  String get kycApprovedBadge;

  /// No description provided for @kycInReviewBadge.
  ///
  /// In en, this message translates to:
  /// **'KYC in review'**
  String get kycInReviewBadge;

  /// No description provided for @kycRejectedBadge.
  ///
  /// In en, this message translates to:
  /// **'KYC rejected'**
  String get kycRejectedBadge;

  /// No description provided for @cashDuesAmount.
  ///
  /// In en, this message translates to:
  /// **'Cash dues {amount}'**
  String cashDuesAmount(String amount);

  /// No description provided for @noCashDues.
  ///
  /// In en, this message translates to:
  /// **'No cash dues'**
  String get noCashDues;

  /// No description provided for @kycAndDocuments.
  ///
  /// In en, this message translates to:
  /// **'KYC & Documents'**
  String get kycAndDocuments;

  /// No description provided for @payoutBankDetails.
  ///
  /// In en, this message translates to:
  /// **'Payout & bank details'**
  String get payoutBankDetails;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @payoutNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set up yet'**
  String get payoutNotSet;

  /// No description provided for @gpsOffGraceTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get gpsOffGraceTitle;

  /// No description provided for @gpsOffGraceBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on GPS within 45 seconds or you will be set Offline.'**
  String get gpsOffGraceBody;

  /// No description provided for @gpsAutoOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You are now Offline'**
  String get gpsAutoOfflineTitle;

  /// No description provided for @gpsAutoOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'You were switched Offline because GPS was turned off.'**
  String get gpsAutoOfflineBody;

  /// No description provided for @gpsActiveRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Active trip: GPS is off'**
  String get gpsActiveRideTitle;

  /// No description provided for @gpsActiveRideBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to keep sharing your trip route.'**
  String get gpsActiveRideBody;

  /// No description provided for @gpsBannerGrace.
  ///
  /// In en, this message translates to:
  /// **'GPS is off · you will go Offline soon'**
  String get gpsBannerGrace;

  /// No description provided for @gpsBannerActiveRide.
  ///
  /// In en, this message translates to:
  /// **'GPS is off · riders cannot see your trip route'**
  String get gpsBannerActiveRide;

  /// No description provided for @turnOnGps.
  ///
  /// In en, this message translates to:
  /// **'Turn on GPS'**
  String get turnOnGps;

  /// No description provided for @gpsNeededPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'GPS is off'**
  String get gpsNeededPromptTitle;

  /// No description provided for @gpsNeededPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on GPS to go Online and receive rides.'**
  String get gpsNeededPromptBody;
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
