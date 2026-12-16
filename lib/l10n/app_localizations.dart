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
  /// **'Enter the 4-digit code sent to'**
  String get otpTitle;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyOtp;

  /// No description provided for @resendOtpInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendOtpInSeconds(String time);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendOtp;

  /// No description provided for @changePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changePhoneNumber;

  /// No description provided for @otpTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait before requesting another OTP.'**
  String get otpTooManyAttempts;

  /// No description provided for @otpResent.
  ///
  /// In en, this message translates to:
  /// **'New code sent'**
  String get otpResent;

  /// No description provided for @otpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the OTP. Please try again.'**
  String get otpSendFailed;

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'That OTP didn\'t work. Please check and try again.'**
  String get otpInvalid;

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

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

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

  /// No description provided for @acceptRide.
  ///
  /// In en, this message translates to:
  /// **'Accept Ride'**
  String get acceptRide;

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
  /// **'Used for Prila Shakthi matching. We confirm it from your ID.'**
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
  /// **'Enter referral code'**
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

  /// No description provided for @payoutStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get payoutStatusPaid;

  /// No description provided for @payoutStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get payoutStatusProcessing;

  /// No description provided for @payoutStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get payoutStatusPending;

  /// No description provided for @payoutStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get payoutStatusFailed;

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

  /// No description provided for @loginHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Login help'**
  String get loginHelpTitle;

  /// No description provided for @helpNoOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Not receiving OTP?'**
  String get helpNoOtpTitle;

  /// No description provided for @helpNoOtpBody.
  ///
  /// In en, this message translates to:
  /// **'Check your signal, wait 30 seconds, and make sure SMS from unknown senders isn\'t blocked. Then tap Resend.'**
  String get helpNoOtpBody;

  /// No description provided for @helpChangedNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Changed your mobile number?'**
  String get helpChangedNumberTitle;

  /// No description provided for @helpChangedNumberBody.
  ///
  /// In en, this message translates to:
  /// **'Contact support so your existing KYC account can be updated to your new number.'**
  String get helpChangedNumberBody;

  /// No description provided for @helpNewPilotTitle.
  ///
  /// In en, this message translates to:
  /// **'New to Prila Pilot?'**
  String get helpNewPilotTitle;

  /// No description provided for @helpNewPilotBody.
  ///
  /// In en, this message translates to:
  /// **'After login, keep your Driving Licence, Vehicle RC and Aadhaar ready for KYC.'**
  String get helpNewPilotBody;

  /// No description provided for @callSupport.
  ///
  /// In en, this message translates to:
  /// **'Call Support'**
  String get callSupport;

  /// No description provided for @whatsappSupport.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Support'**
  String get whatsappSupport;

  /// No description provided for @whatsappSupportMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi Prila Support, I need help logging into the Pilot app'**
  String get whatsappSupportMessage;

  /// No description provided for @supportCallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the dialer. Please call Prila support from your phone.'**
  String get supportCallUnavailable;

  /// No description provided for @supportWhatsappUnavailable.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp isn\'t available on this phone. Try calling support instead.'**
  String get supportWhatsappUnavailable;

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

  /// No description provided for @kycActionNeeded.
  ///
  /// In en, this message translates to:
  /// **'KYC action needed · Tap to re-upload rejected document'**
  String get kycActionNeeded;

  /// No description provided for @reuploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Re-upload Document'**
  String get reuploadDocument;

  /// No description provided for @rejectionReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get rejectionReasonLabel;

  /// No description provided for @defaultBlurryReason.
  ///
  /// In en, this message translates to:
  /// **'Photo was unclear or blurry. Please upload a sharp, well-lit photo.'**
  String get defaultBlurryReason;

  /// No description provided for @docSentForReview.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded · Sent for verification'**
  String get docSentForReview;

  /// No description provided for @docBadgeUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get docBadgeUnderReview;

  /// No description provided for @docBadgeRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get docBadgeRejected;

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

  /// No description provided for @rideAlertDndBanner.
  ///
  /// In en, this message translates to:
  /// **'Allow Do Not Disturb override'**
  String get rideAlertDndBanner;

  /// No description provided for @rideAlertDndBannerHint.
  ///
  /// In en, this message translates to:
  /// **'So ride requests can ring on Silent or Do Not Disturb'**
  String get rideAlertDndBannerHint;

  /// No description provided for @rideAlertDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get rideAlertDismiss;

  /// No description provided for @rideAlertLowVolumeBanner.
  ///
  /// In en, this message translates to:
  /// **'Turn up the side volume button'**
  String get rideAlertLowVolumeBanner;

  /// No description provided for @rideAlertLowVolumeBannerHint.
  ///
  /// In en, this message translates to:
  /// **'So incoming ride alerts are audible'**
  String get rideAlertLowVolumeBannerHint;

  /// No description provided for @offerExpired.
  ///
  /// In en, this message translates to:
  /// **'Offer expired'**
  String get offerExpired;

  /// No description provided for @rideTakenByOther.
  ///
  /// In en, this message translates to:
  /// **'Ride taken by another pilot'**
  String get rideTakenByOther;

  /// No description provided for @locationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission needed'**
  String get locationPermissionTitle;

  /// No description provided for @locationPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Prila Pilot needs your location to show ride requests near you. Allow it in Settings to go online.'**
  String get locationPermissionBody;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet. Check your connection and try again.'**
  String get errorOffline;

  /// No description provided for @errorLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this right now. Please try again.'**
  String get errorLoadFailed;

  /// No description provided for @maintenanceFallback.
  ///
  /// In en, this message translates to:
  /// **'Please try again shortly.'**
  String get maintenanceFallback;

  /// No description provided for @earningsPill.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {trips, plural, =1{1 trip} other{{trips} trips}}'**
  String earningsPill(String amount, int trips);

  /// No description provided for @cashDuesLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Cash dues limit reached'**
  String get cashDuesLimitReached;

  /// No description provided for @recenterMap.
  ///
  /// In en, this message translates to:
  /// **'Recenter map'**
  String get recenterMap;

  /// No description provided for @activeRideBanner.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE RIDE · {status}'**
  String activeRideBanner(String status);

  /// No description provided for @dutyOn.
  ///
  /// In en, this message translates to:
  /// **'ON DUTY'**
  String get dutyOn;

  /// No description provided for @dutyOff.
  ///
  /// In en, this message translates to:
  /// **'OFF DUTY'**
  String get dutyOff;

  /// No description provided for @goButton.
  ///
  /// In en, this message translates to:
  /// **'GO'**
  String get goButton;

  /// No description provided for @onlineFindingTrips.
  ///
  /// In en, this message translates to:
  /// **'You\'re online · Finding trips'**
  String get onlineFindingTrips;

  /// No description provided for @headingToPickup.
  ///
  /// In en, this message translates to:
  /// **'Heading to pickup'**
  String get headingToPickup;

  /// No description provided for @headingToDrop.
  ///
  /// In en, this message translates to:
  /// **'Heading to drop'**
  String get headingToDrop;

  /// No description provided for @waitingForRider.
  ///
  /// In en, this message translates to:
  /// **'Waiting for rider'**
  String get waitingForRider;

  /// No description provided for @tagPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite'**
  String get tagPolite;

  /// No description provided for @tagOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get tagOnTime;

  /// No description provided for @tagFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get tagFriendly;

  /// No description provided for @fareBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Fare breakdown'**
  String get fareBreakdown;

  /// No description provided for @riderPays.
  ///
  /// In en, this message translates to:
  /// **'Rider pays'**
  String get riderPays;

  /// No description provided for @pickupLine.
  ///
  /// In en, this message translates to:
  /// **'Pickup · {distance} · {eta}'**
  String pickupLine(String distance, String eta);

  /// No description provided for @dropLine.
  ///
  /// In en, this message translates to:
  /// **'Drop · {distance} · {eta}'**
  String dropLine(String distance, String eta);

  /// No description provided for @earningsPillToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {amount} · {trips, plural, =1{1 trip} other{{trips} trips}}'**
  String earningsPillToday(String amount, int trips);

  /// No description provided for @shakthiBadge.
  ///
  /// In en, this message translates to:
  /// **'Prila Shakthi'**
  String get shakthiBadge;

  /// No description provided for @promoLabel.
  ///
  /// In en, this message translates to:
  /// **'Promo'**
  String get promoLabel;

  /// No description provided for @welcomeBackName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String welcomeBackName(String name);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @reviewsRatedTrips.
  ///
  /// In en, this message translates to:
  /// **'Based on {count, plural, =1{1 rated trip} other{{count} rated trips}}'**
  String reviewsRatedTrips(int count);

  /// No description provided for @reviewsRollingNote.
  ///
  /// In en, this message translates to:
  /// **'Rolling average of your last 500 trips'**
  String get reviewsRollingNote;

  /// No description provided for @reviewsComplimentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rider compliments'**
  String get reviewsComplimentsTitle;

  /// No description provided for @reviewsComplimentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Compliments from riders will show up here'**
  String get reviewsComplimentsEmpty;

  /// No description provided for @reviewsRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent feedback'**
  String get reviewsRecentTitle;

  /// No description provided for @reviewsRecentTrip.
  ///
  /// In en, this message translates to:
  /// **'Recent trip'**
  String get reviewsRecentTrip;

  /// No description provided for @rideDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} Ride Details'**
  String rideDetailsTitle(String vehicle);

  /// No description provided for @rideIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Ride ID'**
  String get rideIdLabel;

  /// No description provided for @rideStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get rideStatusCompleted;

  /// No description provided for @rideStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get rideStatusCancelled;

  /// No description provided for @yourEarning.
  ///
  /// In en, this message translates to:
  /// **'Your Earning'**
  String get yourEarning;

  /// No description provided for @rideDistanceTime.
  ///
  /// In en, this message translates to:
  /// **'{km} km · {min} min'**
  String rideDistanceTime(String km, String min);

  /// No description provided for @earnFactNoCommission.
  ///
  /// In en, this message translates to:
  /// **'₹0 Commission'**
  String get earnFactNoCommission;

  /// No description provided for @earnFactCommission.
  ///
  /// In en, this message translates to:
  /// **'{percent}% platform fee'**
  String earnFactCommission(String percent);

  /// No description provided for @earnFactPerKm.
  ///
  /// In en, this message translates to:
  /// **'{amount} per km earned'**
  String earnFactPerKm(String amount);

  /// No description provided for @earnFactSurge.
  ///
  /// In en, this message translates to:
  /// **'Surge received: {amount}'**
  String earnFactSurge(String amount);

  /// No description provided for @earnFactBoost.
  ///
  /// In en, this message translates to:
  /// **'Rider boost received: {amount}'**
  String earnFactBoost(String amount);

  /// No description provided for @earnFactCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee for this trip'**
  String get earnFactCancelled;

  /// No description provided for @viewRateCard.
  ///
  /// In en, this message translates to:
  /// **'View Rate Card'**
  String get viewRateCard;

  /// No description provided for @pickupDropInfo.
  ///
  /// In en, this message translates to:
  /// **'Pickup and Drop info'**
  String get pickupDropInfo;

  /// No description provided for @pickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupPoint;

  /// No description provided for @dropPoint.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get dropPoint;

  /// No description provided for @dropPointKm.
  ///
  /// In en, this message translates to:
  /// **'Drop {km} km'**
  String dropPointKm(String km);

  /// No description provided for @paymentInfo.
  ///
  /// In en, this message translates to:
  /// **'Payment info'**
  String get paymentInfo;

  /// No description provided for @customerFare.
  ///
  /// In en, this message translates to:
  /// **'Customer Fare'**
  String get customerFare;

  /// No description provided for @platformFeeCommission.
  ///
  /// In en, this message translates to:
  /// **'Platform Fee / Commission'**
  String get platformFeeCommission;

  /// No description provided for @waitingCharge.
  ///
  /// In en, this message translates to:
  /// **'Waiting charge'**
  String get waitingCharge;

  /// No description provided for @surgeCharge.
  ///
  /// In en, this message translates to:
  /// **'Surge'**
  String get surgeCharge;

  /// No description provided for @riderBoost.
  ///
  /// In en, this message translates to:
  /// **'Rider boost'**
  String get riderBoost;

  /// No description provided for @totalEarning.
  ///
  /// In en, this message translates to:
  /// **'Total Earning'**
  String get totalEarning;

  /// No description provided for @rateCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate Card'**
  String get rateCardTitle;

  /// No description provided for @rateCardFor.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} rates used for this trip'**
  String rateCardFor(String vehicle);

  /// No description provided for @rateBaseFare.
  ///
  /// In en, this message translates to:
  /// **'Base fare'**
  String get rateBaseFare;

  /// No description provided for @ratePerKm.
  ///
  /// In en, this message translates to:
  /// **'Per km'**
  String get ratePerKm;

  /// No description provided for @ratePerMin.
  ///
  /// In en, this message translates to:
  /// **'Per minute'**
  String get ratePerMin;

  /// No description provided for @rateMinimumFare.
  ///
  /// In en, this message translates to:
  /// **'Minimum fare'**
  String get rateMinimumFare;

  /// No description provided for @rateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting charge'**
  String get rateWaiting;

  /// No description provided for @rateWaitingOnTrip.
  ///
  /// In en, this message translates to:
  /// **'{amount} on this trip'**
  String rateWaitingOnTrip(String amount);

  /// No description provided for @rateWaitingNone.
  ///
  /// In en, this message translates to:
  /// **'Added when you wait at pickup'**
  String get rateWaitingNone;

  /// No description provided for @ratePlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get ratePlatformFee;

  /// No description provided for @ratePlatformFeePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the fare'**
  String ratePlatformFeePercent(String percent);

  /// No description provided for @ratePlatformFeeNone.
  ///
  /// In en, this message translates to:
  /// **'No platform fee on this trip'**
  String get ratePlatformFeeNone;

  /// No description provided for @rateCardFootnote.
  ///
  /// In en, this message translates to:
  /// **'Rates are the ones in force when this trip was booked. They can differ by city, vehicle and time.'**
  String get rateCardFootnote;

  /// No description provided for @rideNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this trip.'**
  String get rideNotFound;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get supportTitle;

  /// No description provided for @supportChooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get supportChooseTopic;

  /// No description provided for @supportRideBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Support will look at this trip when you contact them.'**
  String get supportRideBannerBody;

  /// No description provided for @supportLiveHelp.
  ///
  /// In en, this message translates to:
  /// **'Need live help?'**
  String get supportLiveHelp;

  /// No description provided for @supportWhatsappRideMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi Prila Support, I need help with Ride ID {id}'**
  String supportWhatsappRideMessage(String id);

  /// No description provided for @supportWhatsappPilotMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi Prila Support, I need help with the Pilot app'**
  String get supportWhatsappPilotMessage;

  /// No description provided for @faqRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'How to register & complete KYC'**
  String get faqRegisterTitle;

  /// No description provided for @faqRegisterIntro.
  ///
  /// In en, this message translates to:
  /// **'You can go online once Prila approves your documents.'**
  String get faqRegisterIntro;

  /// No description provided for @faqRegisterStep1.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your mobile number and enter the OTP.'**
  String get faqRegisterStep1;

  /// No description provided for @faqRegisterStep2.
  ///
  /// In en, this message translates to:
  /// **'Add your name and choose your vehicle type.'**
  String get faqRegisterStep2;

  /// No description provided for @faqRegisterStep3.
  ///
  /// In en, this message translates to:
  /// **'Upload each document on the KYC screen. Keep it flat, sharp and in good light.'**
  String get faqRegisterStep3;

  /// No description provided for @faqRegisterStep4.
  ///
  /// In en, this message translates to:
  /// **'Add your payout details and submit for review. We will notify you when you are approved.'**
  String get faqRegisterStep4;

  /// No description provided for @faqDocLicence.
  ///
  /// In en, this message translates to:
  /// **'Driving licence (both sides)'**
  String get faqDocLicence;

  /// No description provided for @faqDocRc.
  ///
  /// In en, this message translates to:
  /// **'Vehicle RC'**
  String get faqDocRc;

  /// No description provided for @faqDocAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar card (front and back)'**
  String get faqDocAadhaar;

  /// No description provided for @faqDocSelfie.
  ///
  /// In en, this message translates to:
  /// **'A clear selfie'**
  String get faqDocSelfie;

  /// No description provided for @faqDocVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle photo with number plate visible'**
  String get faqDocVehicle;

  /// No description provided for @faqEarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'How earnings & cash dues work'**
  String get faqEarningsTitle;

  /// No description provided for @faqEarningsIntro.
  ///
  /// In en, this message translates to:
  /// **'Your Earnings tab shows every trip and what you kept.'**
  String get faqEarningsIntro;

  /// No description provided for @faqEarningsStep1.
  ///
  /// In en, this message translates to:
  /// **'Online trips: the fare minus Prila\'s platform fee is added to your wallet.'**
  String get faqEarningsStep1;

  /// No description provided for @faqEarningsStep2.
  ///
  /// In en, this message translates to:
  /// **'Cash trips: you collect the fare from the customer. The platform fee is added to your dues.'**
  String get faqEarningsStep2;

  /// No description provided for @faqEarningsStep3.
  ///
  /// In en, this message translates to:
  /// **'Settle dues from Wallet before they reach the limit. Above the limit you cannot go online.'**
  String get faqEarningsStep3;

  /// No description provided for @faqEarningsStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap any trip in Earnings to see its fare, fee and total.'**
  String get faqEarningsStep4;

  /// No description provided for @faqOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer not reachable / OTP help'**
  String get faqOtpTitle;

  /// No description provided for @faqOtpIntro.
  ///
  /// In en, this message translates to:
  /// **'Wait at the pickup point before you cancel.'**
  String get faqOtpIntro;

  /// No description provided for @faqOtpStep1.
  ///
  /// In en, this message translates to:
  /// **'Call the customer from the trip screen and tell them where you are.'**
  String get faqOtpStep1;

  /// No description provided for @faqOtpStep2.
  ///
  /// In en, this message translates to:
  /// **'Ask for the start OTP shown in the customer\'s app. Never start a trip without it.'**
  String get faqOtpStep2;

  /// No description provided for @faqOtpStep3.
  ///
  /// In en, this message translates to:
  /// **'If the OTP does not work, ask the customer to check they are on the latest trip.'**
  String get faqOtpStep3;

  /// No description provided for @faqOtpStep4.
  ///
  /// In en, this message translates to:
  /// **'If nobody comes after waiting, cancel the trip and choose \"Rider not reachable\".'**
  String get faqOtpStep4;

  /// No description provided for @faqIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a fare or trip issue'**
  String get faqIssueTitle;

  /// No description provided for @faqIssueIntro.
  ///
  /// In en, this message translates to:
  /// **'Share the Ride ID so support can find the trip quickly.'**
  String get faqIssueIntro;

  /// No description provided for @faqIssueStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Earnings, tap the trip, then tap Help. The Ride ID is attached for you.'**
  String get faqIssueStep1;

  /// No description provided for @faqIssueStep2.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong: fare, distance, payment or the customer\'s behaviour.'**
  String get faqIssueStep2;

  /// No description provided for @faqIssueStep3.
  ///
  /// In en, this message translates to:
  /// **'Call or WhatsApp support from the buttons below.'**
  String get faqIssueStep3;

  /// No description provided for @faqIssueStep4.
  ///
  /// In en, this message translates to:
  /// **'Never share your password or OTP with anyone, including support.'**
  String get faqIssueStep4;

  /// No description provided for @faqDocsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Documents you need'**
  String get faqDocsNeeded;

  /// No description provided for @faqSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get faqSteps;

  /// No description provided for @faqWasHelpful.
  ///
  /// In en, this message translates to:
  /// **'Was it helpful?'**
  String get faqWasHelpful;

  /// No description provided for @faqYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get faqYes;

  /// No description provided for @faqNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get faqNo;

  /// No description provided for @faqThanksYes.
  ///
  /// In en, this message translates to:
  /// **'Thanks for letting us know.'**
  String get faqThanksYes;

  /// No description provided for @faqThanksNo.
  ///
  /// In en, this message translates to:
  /// **'Sorry about that. Call or message support and we will help.'**
  String get faqThanksNo;

  /// No description provided for @moreHelpTopics.
  ///
  /// In en, this message translates to:
  /// **'More help topics'**
  String get moreHelpTopics;

  /// No description provided for @mapsConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Maps inside the Prila Pilot App'**
  String get mapsConsentTitle;

  /// No description provided for @mapsConsentPoint1.
  ///
  /// In en, this message translates to:
  /// **'Directions open in your phone\'s maps app, with the route to your pickup or drop.'**
  String get mapsConsentPoint1;

  /// No description provided for @mapsConsentPoint2.
  ///
  /// In en, this message translates to:
  /// **'Your location is used only while you are online or on a trip.'**
  String get mapsConsentPoint2;

  /// No description provided for @mapsConsentPoint3.
  ///
  /// In en, this message translates to:
  /// **'You can stop this anytime from your phone\'s settings.'**
  String get mapsConsentPoint3;

  /// No description provided for @mapsConsentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Prila shares your live location only with the customer on your active trip.'**
  String get mapsConsentPrivacy;

  /// No description provided for @mapsConsentAgree.
  ///
  /// In en, this message translates to:
  /// **'I Agree'**
  String get mapsConsentAgree;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @permAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permAllow;

  /// No description provided for @permCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get permCancel;

  /// No description provided for @permLocationSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location access'**
  String get permLocationSheetTitle;

  /// No description provided for @permLocationSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Prila needs your location to show you nearby trips and guide you to the customer. You can turn it on in Settings.'**
  String get permLocationSheetBody;

  /// No description provided for @obReferralClear.
  ///
  /// In en, this message translates to:
  /// **'Clear referral code'**
  String get obReferralClear;

  /// No description provided for @obReferralApplied.
  ///
  /// In en, this message translates to:
  /// **'Referral code applied'**
  String get obReferralApplied;

  /// No description provided for @obReferralInvalid.
  ///
  /// In en, this message translates to:
  /// **'This referral code isn\'t valid. Check it and try again.'**
  String get obReferralInvalid;

  /// No description provided for @obReferralSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t use your own referral code.'**
  String get obReferralSelf;

  /// No description provided for @obReferralAlreadyOnboarded.
  ///
  /// In en, this message translates to:
  /// **'Referral codes can only be added when you first sign up.'**
  String get obReferralAlreadyOnboarded;

  /// No description provided for @obReferralAlreadyReferred.
  ///
  /// In en, this message translates to:
  /// **'You already have a referral code on your account.'**
  String get obReferralAlreadyReferred;

  /// No description provided for @referReferredWith.
  ///
  /// In en, this message translates to:
  /// **'Referred with code {code}'**
  String referReferredWith(String code);

  /// No description provided for @referAndEarn.
  ///
  /// In en, this message translates to:
  /// **'Refer & Earn'**
  String get referAndEarn;

  /// No description provided for @referIntro.
  ///
  /// In en, this message translates to:
  /// **'Invite fellow pilots & earn {amount} after they complete KYC and {rides, plural, =1{1 ride} other{{rides} rides}}'**
  String referIntro(String amount, int rides);

  /// No description provided for @referYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your referral code'**
  String get referYourCode;

  /// No description provided for @referCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get referCopy;

  /// No description provided for @referCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get referCopied;

  /// No description provided for @referShare.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get referShare;

  /// No description provided for @referShareFallback.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open WhatsApp. The message was copied, so you can paste it anywhere.'**
  String get referShareFallback;

  /// No description provided for @referStatInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get referStatInvited;

  /// No description provided for @referStatQualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get referStatQualified;

  /// No description provided for @referStatEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get referStatEarned;

  /// No description provided for @referInvitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Invited pilots'**
  String get referInvitedTitle;

  /// No description provided for @referEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No invitations yet'**
  String get referEmptyTitle;

  /// No description provided for @referEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Share your code with fellow pilots to start earning.'**
  String get referEmptyBody;

  /// No description provided for @referInvitedPilot.
  ///
  /// In en, this message translates to:
  /// **'Invited pilot'**
  String get referInvitedPilot;

  /// No description provided for @referProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total, plural, =1{1 ride} other{{total} rides}}'**
  String referProgress(int done, int total);

  /// No description provided for @referStatusPending.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get referStatusPending;

  /// No description provided for @referStatusQualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get referStatusQualified;

  /// No description provided for @referStatusCredited.
  ///
  /// In en, this message translates to:
  /// **'Reward paid'**
  String get referStatusCredited;

  /// No description provided for @referStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not eligible'**
  String get referStatusRejected;

  /// No description provided for @supportHelpline.
  ///
  /// In en, this message translates to:
  /// **'Helpline'**
  String get supportHelpline;

  /// No description provided for @supportHoursLine.
  ///
  /// In en, this message translates to:
  /// **'Support hours: {hours}'**
  String supportHoursLine(String hours);

  /// No description provided for @supportRideIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Ride ID'**
  String get supportRideIdLabel;

  /// No description provided for @supportWhatsappKycMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi Prila Support, I need help with my KYC documents'**
  String get supportWhatsappKycMessage;

  /// No description provided for @faqRidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rides & dispatch'**
  String get faqRidesTitle;

  /// No description provided for @faqRidesIntro.
  ///
  /// In en, this message translates to:
  /// **'How trip requests reach you and what to do on a trip.'**
  String get faqRidesIntro;

  /// No description provided for @faqRidesStep1.
  ///
  /// In en, this message translates to:
  /// **'Go online to get requests from customers near you. Only one request is shown at a time.'**
  String get faqRidesStep1;

  /// No description provided for @faqRidesStep2.
  ///
  /// In en, this message translates to:
  /// **'Accept quickly. If another pilot accepts first, the request disappears from your screen.'**
  String get faqRidesStep2;

  /// No description provided for @faqRidesStep3.
  ///
  /// In en, this message translates to:
  /// **'Follow the trip steps: reach pickup, tap Arrived, enter the customer\'s OTP, then drop and collect.'**
  String get faqRidesStep3;

  /// No description provided for @faqSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get faqSafetyTitle;

  /// No description provided for @faqSafetyIntro.
  ///
  /// In en, this message translates to:
  /// **'Your safety comes first on every trip.'**
  String get faqSafetyIntro;

  /// No description provided for @faqSafetyStep1.
  ///
  /// In en, this message translates to:
  /// **'In an emergency tap SOS on the trip screen, then Emergency 112.'**
  String get faqSafetyStep1;

  /// No description provided for @faqSafetyStep2.
  ///
  /// In en, this message translates to:
  /// **'If you feel unsafe, stop the vehicle in a safe place and call the Prila helpline.'**
  String get faqSafetyStep2;

  /// No description provided for @faqSafetyStep3.
  ///
  /// In en, this message translates to:
  /// **'Never share your OTP or password with anyone, including support.'**
  String get faqSafetyStep3;

  /// No description provided for @faqPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Document photo tips'**
  String get faqPhotosTitle;

  /// No description provided for @faqPhotosIntro.
  ///
  /// In en, this message translates to:
  /// **'Blurry or dark photos are the most common reason a document is sent back.'**
  String get faqPhotosIntro;

  /// No description provided for @faqPhotosStep1.
  ///
  /// In en, this message translates to:
  /// **'Place the document flat on a plain surface in daylight or bright light.'**
  String get faqPhotosStep1;

  /// No description provided for @faqPhotosStep2.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone steady and wait for the text to look sharp before you capture.'**
  String get faqPhotosStep2;

  /// No description provided for @faqPhotosStep3.
  ///
  /// In en, this message translates to:
  /// **'Avoid glare, shadows and fingers covering the corners. All four edges must be visible.'**
  String get faqPhotosStep3;

  /// No description provided for @faqPhotosStep4.
  ///
  /// In en, this message translates to:
  /// **'If a document is sent back, open KYC, tap it and upload a new photo.'**
  String get faqPhotosStep4;

  /// No description provided for @faqLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost item on a trip'**
  String get faqLostTitle;

  /// No description provided for @faqLostIntro.
  ///
  /// In en, this message translates to:
  /// **'Share the Ride ID so support can reach the customer for you.'**
  String get faqLostIntro;

  /// No description provided for @faqLostStep1.
  ///
  /// In en, this message translates to:
  /// **'If a customer left something in your vehicle, keep it safe and do not hand it to anyone else.'**
  String get faqLostStep1;

  /// No description provided for @faqLostStep2.
  ///
  /// In en, this message translates to:
  /// **'Call or WhatsApp support from the buttons below. The Ride ID is attached for you.'**
  String get faqLostStep2;

  /// No description provided for @faqLostStep3.
  ///
  /// In en, this message translates to:
  /// **'Support will connect you with the customer to return the item.'**
  String get faqLostStep3;

  /// No description provided for @activeHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip help'**
  String get activeHelpTitle;

  /// No description provided for @activeHelpCustomerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Customer unreachable'**
  String get activeHelpCustomerUnreachable;

  /// No description provided for @activeHelpCustomerUnreachableBody.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the customer at pickup. Choose a cancel reason.'**
  String get activeHelpCustomerUnreachableBody;

  /// No description provided for @callHelpline.
  ///
  /// In en, this message translates to:
  /// **'Call Helpline'**
  String get callHelpline;

  /// No description provided for @activeHelpHelplineBody.
  ///
  /// In en, this message translates to:
  /// **'Talk to Prila support about this trip.'**
  String get activeHelpHelplineBody;

  /// No description provided for @emergency112.
  ///
  /// In en, this message translates to:
  /// **'Emergency 112'**
  String get emergency112;

  /// No description provided for @emergency112Body.
  ///
  /// In en, this message translates to:
  /// **'Police, ambulance or fire.'**
  String get emergency112Body;

  /// No description provided for @waitFreeEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Free wait ends in {time}'**
  String waitFreeEndsIn(String time);

  /// No description provided for @waitBillable.
  ///
  /// In en, this message translates to:
  /// **'Billable wait {time} · ₹{rate}/min'**
  String waitBillable(String time, String rate);

  /// No description provided for @errTooFarFromPickup.
  ///
  /// In en, this message translates to:
  /// **'Move within 150m of the pickup point to mark Arrived'**
  String get errTooFarFromPickup;

  /// No description provided for @errLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Turn on location so we can confirm you are at the pickup'**
  String get errLocationUnavailable;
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
