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
  String get otpTitle => 'OTP నమోదు చేయండి';

  @override
  String otpSubtitle(String phone) {
    return '$phone కు కోడ్ పంపబడింది';
  }

  @override
  String get verifyOtp => 'నిర్ధారించండి';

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
  String get obReferralHint => 'రెఫరల్ కోడ్ (ఐచ్ఛికం)';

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
}
