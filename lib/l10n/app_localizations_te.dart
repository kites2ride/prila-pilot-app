// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'Prila Pilot';

  @override
  String get helloPilot => 'నమస్కారం, పైలట్';

  @override
  String get continueCta => 'కొనసాగించండి';

  @override
  String get phoneLoginTitle => 'మీ ఫోన్ నంబర్ ఇవ్వండి';

  @override
  String get phoneLoginSubtitle => 'మేము ఒక OTP పంపుతాము';

  @override
  String get phoneHint => '10 అంకెల మొబైల్ నంబర్';

  @override
  String get sendOtp => 'OTP పంపండి';

  @override
  String get otpTitle => 'ఈ నంబర్‌కు పంపిన 4 అంకెల కోడ్ నమోదు చేయండి';

  @override
  String get verifyOtp => 'నిర్ధారించండి';

  @override
  String resendOtpInSeconds(String time) {
    return '$time లో కోడ్ మళ్లీ పంపండి';
  }

  @override
  String get resendOtp => 'కోడ్ మళ్లీ పంపండి';

  @override
  String get changePhoneNumber => 'మార్చండి';

  @override
  String get otpTooManyAttempts =>
      'చాలా ప్రయత్నాలు జరిగాయి. మరో OTP అడిగే ముందు దయచేసి వేచి ఉండండి.';

  @override
  String get otpResent => 'కొత్త కోడ్ పంపబడింది';

  @override
  String get otpSendFailed =>
      'OTP పంపడం సాధ్యపడలేదు. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get otpInvalid => 'ఆ OTP సరిపోలేదు. దయచేసి చూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get permissionsTitle => 'లొకేషన్ & నోటిఫికేషన్లు అనుమతించండి';

  @override
  String get permissionsBody =>
      'మీరు ఆన్‌లైన్‌లో ఉన్నప్పుడు రైడ్ రిక్వెస్ట్‌ల కోసం లొకేషన్ అవసరం.';

  @override
  String get allowPermissions => 'అనుమతించండి';

  @override
  String get skipForNow => 'ఇప్పుడు కాదు';

  @override
  String get maintenanceTitle => 'త్వరలో తిరిగి వస్తాము';

  @override
  String get updateRequiredTitle => 'అప్‌డేట్ అవసరం';

  @override
  String get updateOptionalTitle => 'అప్‌డేట్ అందుబాటులో ఉంది';

  @override
  String get updateNow => 'ఇప్పుడు అప్‌డేట్ చేయండి';

  @override
  String get later => 'తర్వాత';

  @override
  String get pressBackAgainToExit => 'నిష్క్రమించడానికి మళ్లీ వెనుకకు నొక్కండి';

  @override
  String get requestTab => 'రిక్వెస్ట్';

  @override
  String get earningTab => 'నా ఆదాయం';

  @override
  String get reviewTab => 'నా రివ్యూ';

  @override
  String get walletTab => 'వాలెట్';

  @override
  String get youAreOnline => 'మీరు ఆన్‌లైన్‌లో ఉన్నారు';

  @override
  String get youAreOffline => 'మీరు ఆఫ్‌లైన్‌లో ఉన్నారు';

  @override
  String get acceptRide => 'రైడ్ అంగీకరించు';

  @override
  String get accept => 'అంగీకరించు';

  @override
  String get skip => 'దాటవేయి';

  @override
  String get obLangTitle => 'మీ భాషను ఎంచుకోండి';

  @override
  String get obContinue => 'కొనసాగించండి';

  @override
  String get obDetailsTitle => 'మీ వివరాలు';

  @override
  String get obCity => 'మీరు పనిచేసే నగరం';

  @override
  String get obVehicle => 'వాహనం / సేవ';

  @override
  String get obFullName => 'పూర్తి పేరు';

  @override
  String get obFullNameNote =>
      'ఆధార్ / డ్రైవింగ్ లైసెన్స్‌లో ఉన్న పేరునే నమోదు చేయండి';

  @override
  String get obDob => 'పుట్టిన తేదీ';

  @override
  String get obDobNote => 'మీకు 18 ఏళ్లు నిండి ఉండాలి';

  @override
  String get obGender => 'లింగం';

  @override
  String get obGenderNote =>
      'ప్రిలా శక్తి మ్యాచింగ్ కోసం. మీ IDతో ధృవీకరిస్తాం.';

  @override
  String get obMale => 'పురుషుడు';

  @override
  String get obFemale => 'స్త్రీ';

  @override
  String get obOther => 'ఇతర';

  @override
  String get obReferralLink => 'రెఫరల్ కోడ్ ఉందా?';

  @override
  String get obReferralHint => 'రెఫరల్ కోడ్ నమోదు చేయండి';

  @override
  String get obHubTitle => 'మీ పత్రాలు';

  @override
  String get obHubSub =>
      'ప్రతి అంశాన్ని పూర్తి చేయండి. మీ పురోగతి ఆటోమేటిక్‌గా సేవ్ అవుతుంది.';

  @override
  String get obPillPending => 'పెండింగ్';

  @override
  String get obPillSaved => 'సేవ్ అయింది';

  @override
  String get obPillInReview => 'సమీక్షలో';

  @override
  String get obPillApproved => 'ఆమోదించబడింది';

  @override
  String get obPillAction => 'చర్య అవసరం';

  @override
  String get obOptional => 'ఐచ్ఛికం';

  @override
  String get obPayoutTitle => 'పేఅవుట్ సెటప్';

  @override
  String get obPayoutSub =>
      'ఇప్పుడు ఐచ్ఛికం. తర్వాత ఎర్నింగ్స్‌లో జోడించవచ్చు.';

  @override
  String get obPayoutAdded => 'జోడించారు';

  @override
  String get obSubmit => 'ధృవీకరణ కోసం సమర్పించండి';

  @override
  String get obSubmitHint =>
      'కొనసాగడానికి అవసరమైన అన్ని పత్రాలను పూర్తి చేయండి';

  @override
  String get obTakePhoto => 'ఫోటో తీయండి';

  @override
  String get obFromGallery => 'గ్యాలరీ నుండి ఎంచుకోండి';

  @override
  String get obFront => 'ముందు వైపు';

  @override
  String get obBack => 'వెనుక వైపు';

  @override
  String get obRetake => 'మళ్లీ తీయండి';

  @override
  String get obSaveDoc => 'పత్రాన్ని సేవ్ చేయండి';

  @override
  String get obSaving => 'సేవ్ అవుతోంది…';

  @override
  String obSentBack(String reason) {
    return 'తిరిగి పంపబడింది: $reason';
  }

  @override
  String get obRulesTitle => 'ముఖ్యమైన నియమాలు';

  @override
  String get obRule1 => 'బైక్ రైడ్‌లకు 2 హెల్మెట్లు తీసుకెళ్లండి';

  @override
  String get obRule2 =>
      'రైడర్‌ను రద్దు చేసి ఆఫ్‌లైన్‌లో చెల్లించమని ఎప్పుడూ అడగవద్దు';

  @override
  String get obRule3 => 'కస్టమర్ OTP నమోదు చేసిన తర్వాతే రైడ్ ప్రారంభించండి';

  @override
  String get obRule4 => 'మీరు నమోదు చేసిన వాహనాన్నే నడపండి';

  @override
  String get obAgree => 'ఈ నియమాలను పాటిస్తానని అంగీకరిస్తున్నాను';

  @override
  String get obBank => 'బ్యాంక్ ఖాతా';

  @override
  String get obUpi => 'UPI';

  @override
  String get obHolder => 'ఖాతాదారు పేరు';

  @override
  String get obAccount => 'ఖాతా నంబర్';

  @override
  String get obAccountConfirm => 'ఖాతా నంబర్‌ను మళ్లీ నమోదు చేయండి';

  @override
  String get obIfsc => 'IFSC కోడ్';

  @override
  String get obUpiId => 'UPI ID';

  @override
  String get obPayoutSave => 'పేఅవుట్ వివరాలు సేవ్ చేయండి';

  @override
  String get obPayoutSaved => 'పేఅవుట్ వివరాలు సేవ్ అయ్యాయి';

  @override
  String obPayoutOnFile(String summary) {
    return 'నమోదైంది: $summary';
  }

  @override
  String get obTrackerTitle => 'ధృవీకరణలో ఉంది';

  @override
  String get obTrackerSub =>
      'సాధారణంగా 24 గంటలు పడుతుంది. ఆమోదం తర్వాత ఆన్‌లైన్‌కు వెళ్లవచ్చు.';

  @override
  String obReupload(String doc) {
    return '$doc మళ్లీ అప్‌లోడ్ చేయండి';
  }

  @override
  String get rideCancelledByRider => 'రైడర్ రైడ్‌ను రద్దు చేశారు';

  @override
  String get obDocUnavailable => 'మీ వాహనానికి ఈ పత్రం అవసరం లేదు.';

  @override
  String get obUploadPartial =>
      'ఒక ఫోటో అప్‌లోడ్ కాలేదు. ఆ ఒక్కటే మళ్లీ పంపడానికి సేవ్ నొక్కండి.';

  @override
  String get youEarn => 'మీ ఆదాయం';

  @override
  String afterPlatformFee(String fare) {
    return 'ప్లాట్‌ఫామ్ ఫీజు తర్వాత · రైడర్ చెల్లించేది $fare';
  }

  @override
  String get kycTitle => 'KYC పూర్తి చేయండి';

  @override
  String get kycSubtitle => 'సమీక్ష కోసం అవసరమైన పత్రాలు అప్‌లోడ్ చేయండి';

  @override
  String get underReviewTitle => 'సమీక్షలో ఉంది';

  @override
  String get underReviewBody =>
      'మా టీమ్ మీ పత్రాలను తనిఖీ చేస్తోంది. ఆమోదం తర్వాత తెలియజేస్తాము.';

  @override
  String get rejectedTitle => 'KYC తిరస్కరించబడింది';

  @override
  String get resubmit => 'మళ్లీ సమర్పించండి';

  @override
  String get darkMode => 'డార్క్ మోడ్';

  @override
  String get language => 'భాష';

  @override
  String get logOut => 'లాగ్ అవుట్';

  @override
  String get deleteAccount => 'అకౌంట్ తొలగించండి';

  @override
  String get retry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get errorGeneric => 'ఏదో తప్పు జరిగింది';

  @override
  String get emptyGeneric => 'ఇంకా ఏమీ లేదు';

  @override
  String get upload => 'అప్‌లోడ్';

  @override
  String get submitKyc => 'సమీక్షకు సమర్పించండి';

  @override
  String get vehicleType => 'వాహన రకం';

  @override
  String get vehicleNumber => 'వాహన నంబర్';

  @override
  String get nameHint => 'మీ పేరు';

  @override
  String get save => 'సేవ్';

  @override
  String get pilotAccount => 'పైలట్ అకౌంట్';

  @override
  String versionLabel(String version) {
    return 'వెర్షన్ $version';
  }

  @override
  String get activeRide => 'యాక్టివ్ రైడ్';

  @override
  String get pickup => 'పికప్';

  @override
  String get drop => 'డ్రాప్';

  @override
  String get fare => 'ఛార్జీ';

  @override
  String get iveArrived => 'నేను వచ్చాను';

  @override
  String get enterRideOtp => 'రైడ్ OTP నమోదు';

  @override
  String get startTrip => 'ట్రిప్ ప్రారంభించండి';

  @override
  String get completeTrip => 'పూర్తి చేసి క్యాష్ తీసుకోండి';

  @override
  String get waitingOffers => 'రైడ్ ఆఫర్ల కోసం వేచి ఉన్నారు…';

  @override
  String get continueTrip => 'ట్రిప్ కొనసాగించండి';

  @override
  String get todaysEarnings => 'నేటి ఆదాయం';

  @override
  String get completedTrips => 'పూర్తైన ట్రిప్స్';

  @override
  String get rangeToday => 'ఈరోజు';

  @override
  String get rangeWeek => 'వారం';

  @override
  String get rangeMonth => 'నెల';

  @override
  String get netEarnings => 'నికర ఆదాయం';

  @override
  String get platformFee => 'ప్లాట్‌ఫామ్ ఫీజు';

  @override
  String get earningsChart => 'ఆదాయ చార్ట్';

  @override
  String get transactions => 'లావాదేవీలు';

  @override
  String get fromReviews => 'రివ్యూల నుండి';

  @override
  String get noReviewsYet => 'ఇంకా రివ్యూలు లేవు';

  @override
  String get withdrawableBalance => 'ఉపసంహరించదగిన బ్యాలెన్స్';

  @override
  String get platformDues => 'ప్లాట్‌ఫామ్ బకాయిలు';

  @override
  String get lifetimeNet => 'మొత్తం నికరం';

  @override
  String get requestPayout => 'పేఅవుట్ అభ్యర్థన';

  @override
  String get amountInr => 'మొత్తం (₹)';

  @override
  String get upiId => 'UPI ID';

  @override
  String get payoutHistory => 'పేఅవుట్ చరిత్ర';

  @override
  String get payoutStatusPaid => 'చెల్లించబడింది';

  @override
  String get payoutStatusProcessing => 'ప్రాసెస్‌లో ఉంది';

  @override
  String get payoutStatusPending => 'పెండింగ్';

  @override
  String get payoutStatusFailed => 'విఫలమైంది';

  @override
  String get payoutRequested => 'పేఅవుట్ అభ్యర్థించబడింది';

  @override
  String get outsideServiceAreaTitle => 'సేవా ప్రాంతం వెలుపల ఉన్నారు';

  @override
  String get locationNeededToGoOnline =>
      'ఆన్‌లైన్ కావడానికి లొకేషన్ ఆన్ చేయండి';

  @override
  String get okGotIt => 'సరే';

  @override
  String get goToPickup => 'పికప్‌కు వెళ్ళండి';

  @override
  String get askRiderOtp => 'రైడర్‌ను OTP అడగండి';

  @override
  String get dropRider => 'రైడర్‌ను దించండి';

  @override
  String get navigate => 'దారి చూపించు';

  @override
  String distanceToPickup(String distance) {
    return 'పికప్‌కు $distance';
  }

  @override
  String tripDistance(String distance) {
    return 'ప్రయాణం $distance';
  }

  @override
  String collectCash(String amount) {
    return '$amount నగదు తీసుకోండి';
  }

  @override
  String get cash => 'నగదు';

  @override
  String get mapLoadFailed =>
      'మ్యాప్ లోడ్ కాలేదు. ఇంటర్నెట్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get mapsAppMissing =>
      'మ్యాప్స్ తెరవలేకపోయాం. Google Maps ఇన్‌స్టాల్ చేసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get showWholeRoute => 'పూర్తి మార్గం చూపించు';

  @override
  String get kycRejectedBody => 'మీ పత్రాలను Prila అడ్మిన్ తిరస్కరించారు.';

  @override
  String kycRejectReason(String reason) {
    return 'కారణం: $reason';
  }

  @override
  String get kycContactAdminHint => 'దయచేసి అడ్మిన్‌ను సంప్రదించండి.';

  @override
  String get contactAdmin => 'అడ్మిన్‌ను సంప్రదించండి';

  @override
  String get reuploadDocuments => 'పత్రాలు మళ్లీ అప్‌లోడ్ చేయండి';

  @override
  String kycSentOn(String date) {
    return '$date న పంపారు';
  }

  @override
  String get uploadAgain => 'దయచేసి మళ్లీ అప్‌లోడ్ చేయండి';

  @override
  String get docUploaded => 'అప్‌లోడ్ అయింది';

  @override
  String get docRequired => 'తప్పనిసరి';

  @override
  String get docOptional => 'ఐచ్ఛికం';

  @override
  String get uploadFailed =>
      'అప్‌లోడ్ విఫలమైంది. ఇంటర్నెట్ చూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get kycPendingMessage =>
      'మీ పత్రాలు సమీక్షలో ఉన్నాయి. Prila ఆమోదించిన తర్వాత మీరు ఆన్‌లైన్ కావచ్చు.';

  @override
  String get kycIncompleteMessage =>
      'ఆన్‌లైన్ కావడానికి మీ పత్రాలు పూర్తి చేయండి.';

  @override
  String get kycDocsMissing => 'దయచేసి అవసరమైన అన్ని పత్రాలు అప్‌లోడ్ చేయండి.';

  @override
  String get vehicleNumberHint => 'RC లో ఉన్నట్లు, ఉదా. TS03AB1234';

  @override
  String get checkAgain => 'మళ్లీ చూడండి';

  @override
  String get vehicleBike => 'బైక్';

  @override
  String get vehicleAuto => 'ఆటో';

  @override
  String get vehicleParcel => 'పార్సెల్';

  @override
  String get vehicleLogistics => 'లాజిస్టిక్స్';

  @override
  String get cancelRide => 'రైడ్ రద్దు చేయండి';

  @override
  String get cancelRideTitle => 'ఎందుకు రద్దు చేస్తున్నారు?';

  @override
  String get reasonVehicleProblem => 'వాహనంలో సమస్య';

  @override
  String get reasonPickupTooFar => 'పికప్ చాలా దూరం';

  @override
  String get reasonRiderNotReachable => 'రైడర్ అందుబాటులో లేరు';

  @override
  String get reasonPersonalEmergency => 'వ్యక్తిగత అత్యవసరం';

  @override
  String get reasonSenderRefused => 'పంపినవారు డబ్బు ఇవ్వలేదు';

  @override
  String get reasonMalePassengerShakthi => 'శక్తి బుకింగ్‌లో పురుష ప్రయాణికుడు';

  @override
  String get reasonNoPenalty => 'జరిమానా లేదు';

  @override
  String get reasonOther => 'ఇతర';

  @override
  String get shakthiOnlyModeTitle => 'శక్తి-ఓన్లీ మోడ్';

  @override
  String get shakthiOnlyModeSubtitle =>
      'మహిళా ప్రయాణికుల రైడ్‌లు మాత్రమే పొందండి';

  @override
  String get shakthiDaytimeParcels =>
      'పగటి పార్సెల్స్ అనుమతించు (ఉ. 6 – సా. 7)';

  @override
  String get safetyPausedBanner =>
      'భద్రతా ధృవీకరణ పెండింగ్‌లో ఉన్నందున ఖాతా నిలిపివేయబడింది. సపోర్ట్‌ను సంప్రదించండి.';

  @override
  String get reasonOtherHint => 'కారణం చెప్పండి';

  @override
  String get keepRide => 'రైడ్ కొనసాగించండి';

  @override
  String get rideCancelledReassign =>
      'రైడ్ రద్దయింది. రైడర్‌కు మరో పైలట్‌ను వెతుకుతున్నాం.';

  @override
  String get parcelCancelled => 'పార్సెల్ అభ్యర్థన రద్దయింది';

  @override
  String get tripStartedNoCancel =>
      'ట్రిప్ ప్రారంభమైంది. రద్దు చేయడానికి Prila సపోర్ట్‌కు కాల్ చేయండి.';

  @override
  String collectFromSender(String amount) {
    return 'ప్రారంభించే ముందు పంపినవారి నుండి $amount నగదు తీసుకోండి';
  }

  @override
  String iCollectedAmount(String amount) {
    return 'నేను $amount తీసుకున్నాను';
  }

  @override
  String collectFromReceiver(String amount) {
    return 'స్వీకరించేవారి నుండి $amount నగదు తీసుకోండి';
  }

  @override
  String get paidAtPickup => 'పికప్ వద్ద చెల్లించారు';

  @override
  String get receiverDidntPay => 'స్వీకరించేవారు డబ్బు ఇవ్వలేదు';

  @override
  String get receiverDidntPayConfirm =>
      'నగదు లేకుండా డెలివరీ పూర్తి చేయాలా? Prila పంపినవారిని సంప్రదిస్తుంది.';

  @override
  String get completeWithoutCash => 'నగదు లేకుండా పూర్తి చేయండి';

  @override
  String get completeDelivery => 'డెలివరీ పూర్తి చేయండి';

  @override
  String get callSender => 'పంపినవారికి కాల్ చేయండి';

  @override
  String get callFailed => 'కాల్ చేయలేకపోయాం. మళ్లీ ప్రయత్నించండి.';

  @override
  String get goOnlineHint =>
      'రైడ్ రిక్వెస్ట్‌లు పొందడానికి ఆన్‌లైన్‌లోకి వెళ్ళండి';

  @override
  String get upi => 'UPI';

  @override
  String get call => 'కాల్';

  @override
  String get riderFallback => 'ప్రిలా రైడర్';

  @override
  String get helpLabel => 'సహాయం';

  @override
  String get helpMessage =>
      'సైన్ ఇన్‌లో ఇబ్బందా? ప్రిలా సపోర్ట్‌ను సంప్రదించండి.';

  @override
  String get loginHelpTitle => 'లాగిన్ సహాయం';

  @override
  String get helpNoOtpTitle => 'OTP రావడం లేదా?';

  @override
  String get helpNoOtpBody =>
      'సిగ్నల్ చూడండి, 30 సెకన్లు వేచి ఉండండి, తెలియని పంపినవారి SMS బ్లాక్ కాలేదని నిర్ధారించుకోండి. తర్వాత మళ్లీ పంపండి నొక్కండి.';

  @override
  String get helpChangedNumberTitle => 'మొబైల్ నంబర్ మార్చారా?';

  @override
  String get helpChangedNumberBody =>
      'మీ ప్రస్తుత KYC ఖాతాను కొత్త నంబర్‌కు మార్చడానికి సపోర్ట్‌ను సంప్రదించండి.';

  @override
  String get helpNewPilotTitle => 'ప్రిలా పైలట్‌కి కొత్తా?';

  @override
  String get helpNewPilotBody =>
      'లాగిన్ తర్వాత KYC కోసం మీ డ్రైవింగ్ లైసెన్స్, వాహన RC, ఆధార్ సిద్ధంగా ఉంచుకోండి.';

  @override
  String get callSupport => 'సపోర్ట్‌కు కాల్ చేయండి';

  @override
  String get whatsappSupport => 'వాట్సాప్ సపోర్ట్';

  @override
  String get whatsappSupportMessage =>
      'హాయ్ ప్రిలా సపోర్ట్, పైలట్ యాప్‌లో లాగిన్ అవ్వడంలో నాకు సహాయం కావాలి';

  @override
  String get supportCallUnavailable =>
      'డయలర్ తెరవలేకపోయాం. దయచేసి మీ ఫోన్ నుండి ప్రిలా సపోర్ట్‌కు కాల్ చేయండి.';

  @override
  String get supportWhatsappUnavailable =>
      'ఈ ఫోన్‌లో వాట్సాప్ అందుబాటులో లేదు. బదులుగా సపోర్ట్‌కు కాల్ చేయండి.';

  @override
  String get consentPrefix => 'కొనసాగడం ద్వారా మీరు 18+ అని మరియు మా ';

  @override
  String get termsLink => 'నిబంధనలు & షరతులు';

  @override
  String get consentAnd => ' మరియు ';

  @override
  String get privacyLink => 'గోప్యతా విధానం';

  @override
  String get consentSuffix => ' లకు అంగీకరిస్తున్నారు.';

  @override
  String get resumeTrip => 'ట్రిప్ కొనసాగించండి →';

  @override
  String get statusHeadingToPickup => 'పికప్‌కు వెళ్తున్నారు';

  @override
  String get statusArrivedAskOtp => 'పికప్ వద్దకు చేరారు • రైడర్ OTP అడగండి';

  @override
  String get statusTripInProgress => 'ట్రిప్ జరుగుతోంది';

  @override
  String get noTransactionsYet => 'ఇంకా లావాదేవీలు లేవు';

  @override
  String get noTransactionsHint =>
      'పూర్తయిన ట్రిప్ చెల్లింపులు ఇక్కడ కనిపిస్తాయి';

  @override
  String get txTripEarnings => 'ట్రిప్ ఆదాయం';

  @override
  String get txCommission => 'ప్లాట్‌ఫామ్ కమిషన్';

  @override
  String get txPlatformFee => 'ప్లాట్‌ఫామ్ ఫీజు';

  @override
  String get txCashCollected => 'వసూలు చేసిన నగదు';

  @override
  String get txIncentive => 'ఇన్సెంటివ్ బోనస్';

  @override
  String get txPayout => 'పేఔట్';

  @override
  String get txDuesSettled => 'బకాయిలు చెల్లించారు';

  @override
  String get txCancellationFee => 'రద్దు రుసుము';

  @override
  String get txAdjustment => 'సర్దుబాటు';

  @override
  String get txCashTrip => 'నగదు ట్రిప్';

  @override
  String get txOnlineTrip => 'ఆన్‌లైన్ ట్రిప్';

  @override
  String get slideToAccept => 'అంగీకరించడానికి స్లైడ్ చేయండి';

  @override
  String get slideToArrive => 'చేరుకున్నానని స్లైడ్ చేయండి';

  @override
  String get slideToComplete => 'రైడ్ పూర్తి చేయడానికి స్లైడ్ చేయండి';

  @override
  String get estEarning => 'అంచనా ఆదాయం';

  @override
  String collectCashBig(String amount) {
    return '$amount నగదు వసూలు చేయండి';
  }

  @override
  String get tripCompleteTitle => 'ట్రిప్ పూర్తయింది';

  @override
  String promoApplied(String amount) {
    return 'ప్రోమో వర్తించింది: $amount తగ్గింపు. చూపిన మొత్తం మాత్రమే వసూలు చేయండి.';
  }

  @override
  String get rateRider => 'రైడర్‌కు రేటింగ్ ఇవ్వండి';

  @override
  String get cashCollectedDone => 'నగదు వసూలైంది • పూర్తి';

  @override
  String get doneCta => 'పూర్తి';

  @override
  String etaMinutes(int minutes) {
    return '$minutes నిమి';
  }

  @override
  String get sos => 'SOS';

  @override
  String get avgPerDay => 'రోజుకు సగటు';

  @override
  String get bestDay => 'ఉత్తమ రోజు';

  @override
  String helloName(String name) {
    return 'నమస్కారం, $name';
  }

  @override
  String reviewsBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రివ్యూల ఆధారంగా',
      one: '1 రివ్యూ ఆధారంగా',
    );
    return '$_temp0';
  }

  @override
  String get reviewTagPolite => 'మర్యాదగా';

  @override
  String get reviewTagSafe => 'సురక్షిత డ్రైవింగ్';

  @override
  String get reviewTagOnTime => 'సమయానికి';

  @override
  String get reviewTagClean => 'శుభ్రమైన వాహనం';

  @override
  String get reviewTagKnewRoute => 'దారి తెలుసు';

  @override
  String get reviewTagRude => 'అమర్యాదగా';

  @override
  String get reviewTagUnsafe => 'ప్రమాదకర డ్రైవింగ్';

  @override
  String get reviewTagExtraMoney => 'ఎక్కువ డబ్బు అడిగారు';

  @override
  String get reviewTagLate => 'ఆలస్యం';

  @override
  String get reviewTagDirty => 'అపరిశుభ్రమైన వాహనం';

  @override
  String get reviewTagWrongRoute => 'తప్పు దారి';

  @override
  String get yourVehicle => 'మీ వాహనం';

  @override
  String get kycApprovedBadge => 'KYC ఆమోదించబడింది';

  @override
  String get kycInReviewBadge => 'KYC సమీక్షలో ఉంది';

  @override
  String get kycRejectedBadge => 'KYC తిరస్కరించబడింది';

  @override
  String get kycActionNeeded =>
      'KYC చర్య అవసరం · తిరస్కరించిన పత్రాన్ని మళ్లీ అప్‌లోడ్ చేయడానికి నొక్కండి';

  @override
  String get reuploadDocument => 'పత్రాన్ని మళ్లీ అప్‌లోడ్ చేయండి';

  @override
  String get rejectionReasonLabel => 'తిరస్కరణకు కారణం';

  @override
  String get defaultBlurryReason =>
      'ఫోటో స్పష్టంగా లేదు లేదా మసకగా ఉంది. దయచేసి స్పష్టమైన, బాగా వెలుతురు ఉన్న ఫోటోను అప్‌లోడ్ చేయండి.';

  @override
  String get docSentForReview => 'పత్రం అప్‌లోడ్ అయింది · ధృవీకరణకు పంపబడింది';

  @override
  String get docBadgeUnderReview => 'సమీక్షలో ఉంది';

  @override
  String get docBadgeRejected => 'తిరస్కరించబడింది';

  @override
  String cashDuesAmount(String amount) {
    return 'క్యాష్ బకాయిలు $amount';
  }

  @override
  String get noCashDues => 'క్యాష్ బకాయిలు లేవు';

  @override
  String get kycAndDocuments => 'KYC & పత్రాలు';

  @override
  String get payoutBankDetails => 'పేఅవుట్ & బ్యాంక్ వివరాలు';

  @override
  String get helpSupport => 'సహాయం & సపోర్ట్';

  @override
  String get payoutNotSet => 'ఇంకా సెటప్ చేయలేదు';

  @override
  String get gpsOffGraceTitle => 'లొకేషన్ ఆఫ్‌లో ఉంది';

  @override
  String get gpsOffGraceBody =>
      '45 సెకన్లలోపు GPS ఆన్ చేయండి, లేకపోతే మీరు ఆఫ్‌లైన్ అవుతారు.';

  @override
  String get gpsAutoOfflineTitle => 'మీరు ఇప్పుడు ఆఫ్‌లైన్‌లో ఉన్నారు';

  @override
  String get gpsAutoOfflineBody =>
      'GPS ఆఫ్ చేయడం వల్ల మిమ్మల్ని ఆఫ్‌లైన్ చేశాం.';

  @override
  String get gpsActiveRideTitle => 'ట్రిప్ జరుగుతోంది: GPS ఆఫ్‌లో ఉంది';

  @override
  String get gpsActiveRideBody =>
      'ట్రిప్ మార్గాన్ని షేర్ చేయడానికి లొకేషన్ ఆన్ చేయండి.';

  @override
  String get gpsBannerGrace => 'GPS ఆఫ్‌లో ఉంది · త్వరలో ఆఫ్‌లైన్ అవుతారు';

  @override
  String get gpsBannerActiveRide =>
      'GPS ఆఫ్‌లో ఉంది · రైడర్ మీ ట్రిప్ మార్గం చూడలేరు';

  @override
  String get turnOnGps => 'GPS ఆన్ చేయండి';

  @override
  String get gpsNeededPromptTitle => 'GPS ఆఫ్‌లో ఉంది';

  @override
  String get gpsNeededPromptBody =>
      'ఆన్‌లైన్ అయి రైడ్‌లు పొందడానికి GPS ఆన్ చేయండి.';

  @override
  String get rideAlertDndBanner => 'Do Not Disturb ఓవర్‌రైడ్‌ను అనుమతించండి';

  @override
  String get rideAlertDndBannerHint =>
      'సైలెంట్ లేదా Do Not Disturb లో కూడా రైడ్ అభ్యర్థనలు మోగడానికి';

  @override
  String get rideAlertDismiss => 'మూసివేయి';

  @override
  String get rideAlertLowVolumeBanner =>
      'సైడ్ వాల్యూమ్ బటన్‌తో వాల్యూమ్ పెంచండి';

  @override
  String get rideAlertLowVolumeBannerHint => 'రైడ్ అలర్ట్‌లు వినిపించడానికి';

  @override
  String get offerExpired => 'ఆఫర్ గడువు ముగిసింది';

  @override
  String get rideTakenByOther => 'ఈ రైడ్‌ను మరో పైలట్ తీసుకున్నారు';

  @override
  String get locationPermissionTitle => 'లొకేషన్ అనుమతి అవసరం';

  @override
  String get locationPermissionBody =>
      'మీ దగ్గరి రైడ్ అభ్యర్థనలు చూపడానికి Prila Pilot కు మీ లొకేషన్ కావాలి. ఆన్‌లైన్ కావడానికి సెట్టింగ్స్‌లో అనుమతించండి.';

  @override
  String get openSettings => 'సెట్టింగ్స్ తెరవండి';

  @override
  String get errorOffline =>
      'ఇంటర్నెట్ లేదు. కనెక్షన్ చూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get errorLoadFailed =>
      'ఇప్పుడు ఇది లోడ్ కాలేదు. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get maintenanceFallback =>
      'దయచేసి కొంత సేపటి తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String earningsPill(String amount, int trips) {
    String _temp0 = intl.Intl.pluralLogic(
      trips,
      locale: localeName,
      other: '$trips ట్రిప్పులు',
      one: '1 ట్రిప్',
    );
    return '$amount · $_temp0';
  }

  @override
  String get cashDuesLimitReached => 'క్యాష్ బకాయిల పరిమితి చేరింది';

  @override
  String get recenterMap => 'మ్యాప్‌ను మధ్యకు తీసుకురా';

  @override
  String activeRideBanner(String status) {
    return 'యాక్టివ్ రైడ్ · $status';
  }

  @override
  String get dutyOn => 'డ్యూటీలో';

  @override
  String get dutyOff => 'డ్యూటీ ఆఫ్';

  @override
  String get goButton => 'గో';

  @override
  String get onlineFindingTrips =>
      'మీరు ఆన్‌లైన్‌లో ఉన్నారు · ట్రిప్‌ల కోసం వెతుకుతోంది';

  @override
  String get headingToPickup => 'పికప్‌కు వెళ్తున్నారు';

  @override
  String get headingToDrop => 'డ్రాప్‌కు వెళ్తున్నారు';

  @override
  String get waitingForRider => 'రైడర్ కోసం వేచి ఉన్నారు';

  @override
  String get tagPolite => 'మర్యాదగా';

  @override
  String get tagOnTime => 'సమయానికి';

  @override
  String get tagFriendly => 'స్నేహపూర్వకం';

  @override
  String get fareBreakdown => 'ఛార్జీ వివరాలు';

  @override
  String get riderPays => 'రైడర్ చెల్లించేది';

  @override
  String pickupLine(String distance, String eta) {
    return 'పికప్ · $distance · $eta';
  }

  @override
  String dropLine(String distance, String eta) {
    return 'డ్రాప్ · $distance · $eta';
  }

  @override
  String earningsPillToday(String amount, int trips) {
    String _temp0 = intl.Intl.pluralLogic(
      trips,
      locale: localeName,
      other: '$trips ట్రిప్పులు',
      one: '1 ట్రిప్',
    );
    return 'ఈ రోజు · $amount · $_temp0';
  }

  @override
  String get shakthiBadge => 'ప్రైలా శక్తి';

  @override
  String get promoLabel => 'ప్రోమో';

  @override
  String welcomeBackName(String name) {
    return 'తిరిగి స్వాగతం, $name';
  }

  @override
  String get welcomeBack => 'తిరిగి స్వాగతం';

  @override
  String reviewsRatedTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రేటింగ్ పొందిన ట్రిప్‌ల ఆధారంగా',
      one: '1 రేటింగ్ పొందిన ట్రిప్ ఆధారంగా',
    );
    return '$_temp0';
  }

  @override
  String get reviewsRollingNote => 'మీ చివరి 500 ట్రిప్‌ల సగటు';

  @override
  String get reviewsComplimentsTitle => 'రైడర్ ప్రశంసలు';

  @override
  String get reviewsComplimentsEmpty => 'రైడర్ల ప్రశంసలు ఇక్కడ కనిపిస్తాయి';

  @override
  String get reviewsRecentTitle => 'ఇటీవలి అభిప్రాయాలు';

  @override
  String get reviewsRecentTrip => 'ఇటీవలి ట్రిప్';

  @override
  String rideDetailsTitle(String vehicle) {
    return '$vehicle రైడ్ వివరాలు';
  }

  @override
  String get rideIdLabel => 'రైడ్ ఐడి';

  @override
  String get rideStatusCompleted => 'పూర్తయింది';

  @override
  String get rideStatusCancelled => 'రద్దయింది';

  @override
  String get yourEarning => 'మీ సంపాదన';

  @override
  String rideDistanceTime(String km, String min) {
    return '$km కి.మీ · $min నిమి';
  }

  @override
  String get earnFactNoCommission => '₹0 కమిషన్';

  @override
  String earnFactCommission(String percent) {
    return '$percent% ప్లాట్‌ఫాం ఫీజు';
  }

  @override
  String earnFactPerKm(String amount) {
    return 'కి.మీ.కు $amount సంపాదన';
  }

  @override
  String earnFactSurge(String amount) {
    return 'సర్జ్ అందింది: $amount';
  }

  @override
  String earnFactBoost(String amount) {
    return 'రైడర్ బూస్ట్ అందింది: $amount';
  }

  @override
  String get earnFactCancelled => 'ఈ ట్రిప్ రద్దు ఫీజు';

  @override
  String get viewRateCard => 'రేట్ కార్డ్ చూడండి';

  @override
  String get pickupDropInfo => 'పికప్ మరియు డ్రాప్ వివరాలు';

  @override
  String get pickupPoint => 'పికప్';

  @override
  String get dropPoint => 'డ్రాప్';

  @override
  String dropPointKm(String km) {
    return 'డ్రాప్ $km కి.మీ';
  }

  @override
  String get paymentInfo => 'చెల్లింపు వివరాలు';

  @override
  String get customerFare => 'కస్టమర్ ఛార్జీ';

  @override
  String get platformFeeCommission => 'ప్లాట్‌ఫాం ఫీజు / కమిషన్';

  @override
  String get waitingCharge => 'వెయిటింగ్ చార్జ్';

  @override
  String get surgeCharge => 'సర్జ్';

  @override
  String get riderBoost => 'రైడర్ బూస్ట్';

  @override
  String get totalEarning => 'మొత్తం సంపాదన';

  @override
  String get rateCardTitle => 'రేట్ కార్డ్';

  @override
  String rateCardFor(String vehicle) {
    return 'ఈ ట్రిప్‌కు వాడిన $vehicle రేట్లు';
  }

  @override
  String get rateBaseFare => 'బేస్ ఛార్జీ';

  @override
  String get ratePerKm => 'కి.మీ.కు';

  @override
  String get ratePerMin => 'నిమిషానికి';

  @override
  String get rateMinimumFare => 'కనీస ఛార్జీ';

  @override
  String get rateWaiting => 'వెయిటింగ్ ఛార్జ్';

  @override
  String rateWaitingOnTrip(String amount) {
    return 'ఈ ట్రిప్‌లో $amount';
  }

  @override
  String get rateWaitingNone => 'పికప్ వద్ద ఆగితే కలుస్తుంది';

  @override
  String get ratePlatformFee => 'ప్లాట్‌ఫాం ఫీజు';

  @override
  String ratePlatformFeePercent(String percent) {
    return 'ఛార్జీలో $percent%';
  }

  @override
  String get ratePlatformFeeNone => 'ఈ ట్రిప్‌కు ప్లాట్‌ఫాం ఫీజు లేదు';

  @override
  String get rateCardFootnote =>
      'ఇవి ఈ ట్రిప్ బుక్ అయినప్పుడు అమలులో ఉన్న రేట్లు. నగరం, వాహనం, సమయాన్ని బట్టి మారవచ్చు.';

  @override
  String get rideNotFound => 'ఈ ట్రిప్ లోడ్ కాలేదు.';

  @override
  String get supportTitle => 'సహాయం & మద్దతు';

  @override
  String get supportChooseTopic => 'ఒక అంశాన్ని ఎంచుకోండి';

  @override
  String get supportRideBannerBody =>
      'మీరు సంప్రదించినప్పుడు సపోర్ట్ ఈ ట్రిప్‌ను చూస్తుంది.';

  @override
  String get supportLiveHelp => 'నేరుగా సహాయం కావాలా?';

  @override
  String supportWhatsappRideMessage(String id) {
    return 'హాయ్ ప్రిలా సపోర్ట్, రైడ్ ఐడి $id విషయంలో నాకు సహాయం కావాలి';
  }

  @override
  String get supportWhatsappPilotMessage =>
      'హాయ్ ప్రిలా సపోర్ట్, పైలట్ యాప్ విషయంలో నాకు సహాయం కావాలి';

  @override
  String get faqRegisterTitle => 'నమోదు & KYC ఎలా పూర్తి చేయాలి';

  @override
  String get faqRegisterIntro =>
      'ప్రిలా మీ డాక్యుమెంట్లను ఆమోదించిన తర్వాత మీరు ఆన్‌లైన్ కావచ్చు.';

  @override
  String get faqRegisterStep1 => 'మొబైల్ నంబర్‌తో సైన్ ఇన్ చేసి OTP ఇవ్వండి.';

  @override
  String get faqRegisterStep2 => 'మీ పేరు చేర్చి వాహన రకాన్ని ఎంచుకోండి.';

  @override
  String get faqRegisterStep3 =>
      'KYC స్క్రీన్‌లో ప్రతి డాక్యుమెంట్ అప్‌లోడ్ చేయండి. సమతలంగా, స్పష్టంగా, మంచి వెలుతురులో తీయండి.';

  @override
  String get faqRegisterStep4 =>
      'పేఅవుట్ వివరాలు చేర్చి సమీక్షకు పంపండి. ఆమోదం అయినప్పుడు మీకు తెలియజేస్తాం.';

  @override
  String get faqDocLicence => 'డ్రైవింగ్ లైసెన్స్ (రెండు వైపులా)';

  @override
  String get faqDocRc => 'వాహన RC';

  @override
  String get faqDocAadhaar => 'ఆధార్ కార్డ్ (ముందు, వెనుక)';

  @override
  String get faqDocSelfie => 'స్పష్టమైన సెల్ఫీ';

  @override
  String get faqDocVehicle => 'నంబర్ ప్లేట్ కనిపించేలా వాహన ఫోటో';

  @override
  String get faqEarningsTitle => 'సంపాదన & క్యాష్ డ్యూస్ ఎలా పని చేస్తాయి';

  @override
  String get faqEarningsIntro =>
      'మీ సంపాదన ట్యాబ్‌లో ప్రతి ట్రిప్, మీకు మిగిలిన మొత్తం కనిపిస్తాయి.';

  @override
  String get faqEarningsStep1 =>
      'ఆన్‌లైన్ ట్రిప్‌లు: ఛార్జీ నుంచి ప్రిలా ప్లాట్‌ఫాం ఫీజు తీసి మిగిలింది వాలెట్‌లో కలుస్తుంది.';

  @override
  String get faqEarningsStep2 =>
      'క్యాష్ ట్రిప్‌లు: కస్టమర్ నుంచి ఛార్జీ మీరు తీసుకుంటారు. ప్లాట్‌ఫాం ఫీజు మీ డ్యూస్‌లో కలుస్తుంది.';

  @override
  String get faqEarningsStep3 =>
      'డ్యూస్ పరిమితి చేరేలోపు వాలెట్ నుంచి చెల్లించండి. పరిమితి దాటితే ఆన్‌లైన్ కాలేరు.';

  @override
  String get faqEarningsStep4 =>
      'సంపాదనలో ఏ ట్రిప్‌పై నొక్కినా ఛార్జీ, ఫీజు, మొత్తం కనిపిస్తాయి.';

  @override
  String get faqOtpTitle => 'కస్టమర్ దొరకలేదు / OTP సహాయం';

  @override
  String get faqOtpIntro => 'రద్దు చేసే ముందు పికప్ పాయింట్ వద్ద వేచి ఉండండి.';

  @override
  String get faqOtpStep1 =>
      'ట్రిప్ స్క్రీన్ నుంచి కస్టమర్‌కు కాల్ చేసి మీరు ఎక్కడ ఉన్నారో చెప్పండి.';

  @override
  String get faqOtpStep2 =>
      'కస్టమర్ యాప్‌లో కనిపించే స్టార్ట్ OTP అడగండి. అది లేకుండా ట్రిప్ మొదలుపెట్టకండి.';

  @override
  String get faqOtpStep3 =>
      'OTP పని చేయకపోతే, కస్టమర్ తాజా ట్రిప్‌లో ఉన్నారేమో చూసుకోమనండి.';

  @override
  String get faqOtpStep4 =>
      'ఎదురుచూసినా ఎవరూ రాకపోతే ట్రిప్ రద్దు చేసి \"రైడర్ అందుబాటులో లేరు\" ఎంచుకోండి.';

  @override
  String get faqIssueTitle => 'ఛార్జీ లేదా ట్రిప్ సమస్యను నివేదించండి';

  @override
  String get faqIssueIntro =>
      'సపోర్ట్ ట్రిప్‌ను త్వరగా కనుగొనేలా రైడ్ ఐడి చెప్పండి.';

  @override
  String get faqIssueStep1 =>
      'సంపాదనలో ట్రిప్‌పై నొక్కి, సహాయం నొక్కండి. రైడ్ ఐడి దానంతట అదే జతవుతుంది.';

  @override
  String get faqIssueStep2 =>
      'ఏం తప్పు జరిగిందో చెప్పండి: ఛార్జీ, దూరం, చెల్లింపు లేదా కస్టమర్ ప్రవర్తన.';

  @override
  String get faqIssueStep3 =>
      'కింది బటన్లతో సపోర్ట్‌కు కాల్ లేదా వాట్సాప్ చేయండి.';

  @override
  String get faqIssueStep4 =>
      'మీ పాస్‌వర్డ్ లేదా OTP ని సపోర్ట్‌తో సహా ఎవరికీ చెప్పకండి.';

  @override
  String get faqDocsNeeded => 'మీకు కావాల్సిన డాక్యుమెంట్లు';

  @override
  String get faqSteps => 'దశలు';

  @override
  String get faqWasHelpful => 'ఇది ఉపయోగపడిందా?';

  @override
  String get faqYes => 'అవును';

  @override
  String get faqNo => 'కాదు';

  @override
  String get faqThanksYes => 'తెలియజేసినందుకు ధన్యవాదాలు.';

  @override
  String get faqThanksNo =>
      'క్షమించండి. సపోర్ట్‌కు కాల్ లేదా మెసేజ్ చేయండి, మేము సహాయం చేస్తాం.';

  @override
  String get moreHelpTopics => 'మరిన్ని సహాయ అంశాలు';

  @override
  String get mapsConsentTitle => 'ప్రిలా పైలట్ యాప్‌లో మ్యాప్స్ వాడండి';

  @override
  String get mapsConsentPoint1 =>
      'దిశలు మీ ఫోన్ మ్యాప్స్ యాప్‌లో తెరుచుకుంటాయి, పికప్ లేదా డ్రాప్ వరకు మార్గంతో.';

  @override
  String get mapsConsentPoint2 =>
      'మీరు ఆన్‌లైన్‌లో ఉన్నప్పుడు లేదా ట్రిప్‌లో ఉన్నప్పుడు మాత్రమే మీ లొకేషన్ వాడతాం.';

  @override
  String get mapsConsentPoint3 =>
      'మీ ఫోన్ సెట్టింగ్స్ నుంచి దీన్ని ఎప్పుడైనా ఆపవచ్చు.';

  @override
  String get mapsConsentPrivacy =>
      'మీ ప్రస్తుత ట్రిప్‌లోని కస్టమర్‌తో మాత్రమే ప్రిలా మీ లైవ్ లొకేషన్ పంచుకుంటుంది.';

  @override
  String get mapsConsentAgree => 'నేను అంగీకరిస్తున్నాను';

  @override
  String get notNow => 'ఇప్పుడు కాదు';

  @override
  String get permAllow => 'అనుమతించు';

  @override
  String get permCancel => 'రద్దు చేయి';

  @override
  String get permLocationSheetTitle => 'లొకేషన్ యాక్సెస్ అనుమతించండి';

  @override
  String get permLocationSheetBody =>
      'దగ్గరలోని ట్రిప్‌లు చూపడానికి, కస్టమర్ వద్దకు దారి చూపడానికి ప్రిలాకు మీ లొకేషన్ కావాలి. సెట్టింగ్స్‌లో ఆన్ చేయవచ్చు.';

  @override
  String get obReferralClear => 'రెఫరల్ కోడ్ తొలగించండి';

  @override
  String get obReferralApplied => 'రెఫరల్ కోడ్ వర్తింపజేయబడింది';

  @override
  String get obReferralInvalid =>
      'ఈ రెఫరల్ కోడ్ చెల్లదు. సరిచూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get obReferralSelf => 'మీ సొంత రెఫరల్ కోడ్‌ను ఉపయోగించలేరు.';

  @override
  String get obReferralAlreadyOnboarded =>
      'రెఫరల్ కోడ్‌ను మొదటిసారి సైన్ అప్ చేసేటప్పుడు మాత్రమే జోడించగలరు.';

  @override
  String get obReferralAlreadyReferred =>
      'మీ ఖాతాలో ఇప్పటికే రెఫరల్ కోడ్ ఉంది.';

  @override
  String referReferredWith(String code) {
    return '$code కోడ్‌తో రెఫర్ అయ్యారు';
  }

  @override
  String get referAndEarn => 'రెఫర్ చేసి సంపాదించండి';

  @override
  String referIntro(String amount, int rides) {
    String _temp0 = intl.Intl.pluralLogic(
      rides,
      locale: localeName,
      other: '$rides రైడ్‌లు',
    );
    return 'తోటి పైలట్‌లను ఆహ్వానించండి. వారు KYC మరియు $_temp0 పూర్తి చేసిన తర్వాత $amount సంపాదించండి';
  }

  @override
  String get referYourCode => 'మీ రెఫరల్ కోడ్';

  @override
  String get referCopy => 'కోడ్ కాపీ చేయండి';

  @override
  String get referCopied => 'కోడ్ కాపీ అయింది';

  @override
  String get referShare => 'వాట్సాప్ ద్వారా షేర్ చేయండి';

  @override
  String get referShareFallback =>
      'వాట్సాప్ తెరవలేకపోయాం. సందేశం కాపీ అయింది, ఎక్కడైనా పేస్ట్ చేయవచ్చు.';

  @override
  String get referStatInvited => 'ఆహ్వానించినవారు';

  @override
  String get referStatQualified => 'అర్హత పొందినవారు';

  @override
  String get referStatEarned => 'సంపాదన';

  @override
  String get referInvitedTitle => 'ఆహ్వానించిన పైలట్‌లు';

  @override
  String get referEmptyTitle => 'ఇంకా ఆహ్వానాలు లేవు';

  @override
  String get referEmptyBody =>
      'సంపాదన మొదలుపెట్టడానికి మీ కోడ్‌ను తోటి పైలట్‌లకు షేర్ చేయండి.';

  @override
  String get referInvitedPilot => 'ఆహ్వానించిన పైలట్';

  @override
  String referProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total రైడ్‌లు',
    );
    return '$done / $_temp0';
  }

  @override
  String get referStatusPending => 'కొనసాగుతోంది';

  @override
  String get referStatusQualified => 'అర్హత పొందారు';

  @override
  String get referStatusCredited => 'రివార్డ్ చెల్లించబడింది';

  @override
  String get referStatusRejected => 'అర్హత లేదు';

  @override
  String get supportHelpline => 'హెల్ప్‌లైన్';

  @override
  String supportHoursLine(String hours) {
    return 'సపోర్ట్ సమయాలు: $hours';
  }

  @override
  String get supportRideIdLabel => 'రైడ్ ఐడి';

  @override
  String get supportWhatsappKycMessage =>
      'హాయ్ ప్రిలా సపోర్ట్, నా KYC డాక్యుమెంట్ల విషయంలో నాకు సహాయం కావాలి';

  @override
  String get faqRidesTitle => 'రైడ్‌లు & డిస్పాచ్';

  @override
  String get faqRidesIntro =>
      'ట్రిప్ రిక్వెస్ట్‌లు మీకు ఎలా వస్తాయి, ట్రిప్‌లో ఏం చేయాలి.';

  @override
  String get faqRidesStep1 =>
      'మీ దగ్గరలోని కస్టమర్ల రిక్వెస్ట్‌ల కోసం ఆన్‌లైన్‌లోకి వెళ్లండి. ఒకేసారి ఒక రిక్వెస్ట్ మాత్రమే కనిపిస్తుంది.';

  @override
  String get faqRidesStep2 =>
      'త్వరగా అంగీకరించండి. మరొక పైలట్ ముందుగా అంగీకరిస్తే, రిక్వెస్ట్ మీ స్క్రీన్ నుండి మాయమవుతుంది.';

  @override
  String get faqRidesStep3 =>
      'ట్రిప్ దశలను అనుసరించండి: పికప్‌కు చేరండి, చేరాను నొక్కండి, కస్టమర్ OTP ఇవ్వండి, తర్వాత డ్రాప్ చేసి డబ్బు తీసుకోండి.';

  @override
  String get faqSafetyTitle => 'భద్రత';

  @override
  String get faqSafetyIntro => 'ప్రతి ట్రిప్‌లో మీ భద్రతే ముఖ్యం.';

  @override
  String get faqSafetyStep1 =>
      'అత్యవసర పరిస్థితిలో ట్రిప్ స్క్రీన్‌లో SOS నొక్కి, ఆపై ఎమర్జెన్సీ 112 నొక్కండి.';

  @override
  String get faqSafetyStep2 =>
      'అసురక్షితంగా అనిపిస్తే, వాహనాన్ని సురక్షిత ప్రదేశంలో ఆపి ప్రిలా హెల్ప్‌లైన్‌కు కాల్ చేయండి.';

  @override
  String get faqSafetyStep3 =>
      'మీ OTP లేదా పాస్‌వర్డ్‌ను సపోర్ట్‌తో సహా ఎవరికీ చెప్పవద్దు.';

  @override
  String get faqPhotosTitle => 'డాక్యుమెంట్ ఫోటో చిట్కాలు';

  @override
  String get faqPhotosIntro =>
      'డాక్యుమెంట్ వెనక్కి రావడానికి అస్పష్టమైన లేదా చీకటి ఫోటోలే ప్రధాన కారణం.';

  @override
  String get faqPhotosStep1 =>
      'డాక్యుమెంట్‌ను పగటి వెలుతురులో లేదా మంచి వెలుతురులో సాదా ఉపరితలంపై చదునుగా ఉంచండి.';

  @override
  String get faqPhotosStep2 =>
      'ఫోన్‌ను స్థిరంగా పట్టుకుని, అక్షరాలు స్పష్టంగా కనిపించే వరకు ఆగి ఫోటో తీయండి.';

  @override
  String get faqPhotosStep3 =>
      'మెరుపు, నీడలు, మూలలను కప్పే వేళ్లను నివారించండి. నాలుగు అంచులు కనిపించాలి.';

  @override
  String get faqPhotosStep4 =>
      'డాక్యుమెంట్ వెనక్కి వస్తే, KYC తెరిచి దాన్ని నొక్కి కొత్త ఫోటో అప్‌లోడ్ చేయండి.';

  @override
  String get faqLostTitle => 'ట్రిప్‌లో మర్చిపోయిన వస్తువు';

  @override
  String get faqLostIntro =>
      'రైడ్ ఐడి చెప్పండి, సపోర్ట్ మీ తరఫున కస్టమర్‌ను సంప్రదిస్తుంది.';

  @override
  String get faqLostStep1 =>
      'కస్టమర్ వాహనంలో ఏదైనా మర్చిపోతే, దాన్ని భద్రంగా ఉంచండి, వేరే ఎవరికీ ఇవ్వవద్దు.';

  @override
  String get faqLostStep2 =>
      'కింద ఉన్న బటన్‌లతో సపోర్ట్‌కు కాల్ లేదా వాట్సాప్ చేయండి. రైడ్ ఐడి మీ కోసం జతచేయబడుతుంది.';

  @override
  String get faqLostStep3 =>
      'వస్తువును తిరిగి ఇవ్వడానికి సపోర్ట్ మిమ్మల్ని కస్టమర్‌తో కలుపుతుంది.';

  @override
  String get activeHelpTitle => 'ట్రిప్ సహాయం';

  @override
  String get activeHelpCustomerUnreachable => 'కస్టమర్ అందుబాటులో లేరు';

  @override
  String get activeHelpCustomerUnreachableBody =>
      'పికప్ వద్ద కస్టమర్‌ను సంప్రదించలేకపోతున్నారా? రద్దు కారణాన్ని ఎంచుకోండి.';

  @override
  String get callHelpline => 'హెల్ప్‌లైన్‌కు కాల్ చేయండి';

  @override
  String get activeHelpHelplineBody =>
      'ఈ ట్రిప్ గురించి ప్రిలా సపోర్ట్‌తో మాట్లాడండి.';

  @override
  String get emergency112 => 'ఎమర్జెన్సీ 112';

  @override
  String get emergency112Body => 'పోలీస్, అంబులెన్స్ లేదా ఫైర్.';

  @override
  String waitFreeEndsIn(String time) {
    return 'ఉచిత వెయిటింగ్ $timeలో ముగుస్తుంది';
  }

  @override
  String waitBillable(String time, String rate) {
    return 'చార్జ్ అయ్యే వెయిటింగ్ $time · ₹$rate/నిమి';
  }

  @override
  String get errTooFarFromPickup =>
      'చేరుకున్నట్లు గుర్తించడానికి పికప్ పాయింట్‌కు 150 మీటర్ల లోపలకు వెళ్లండి';

  @override
  String get errLocationUnavailable =>
      'మీరు పికప్ వద్ద ఉన్నారని నిర్ధారించడానికి లొకేషన్ ఆన్ చేయండి';
}
