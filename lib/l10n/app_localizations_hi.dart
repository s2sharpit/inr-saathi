// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'INR साथी';

  @override
  String get tabToday => 'आज';

  @override
  String get tabInr => 'INR';

  @override
  String get tabMeds => 'दवाइयाँ';

  @override
  String get tabHistory => 'इतिहास';

  @override
  String get medicinesTitle => 'दवाइयाँ';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get setUpProfile => 'अपनी प्रोफ़ाइल बनाएँ';

  @override
  String get editProfile => 'प्रोफ़ाइल बदलें';

  @override
  String get openProfile => 'प्रोफ़ाइल खोलें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'मिटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get undo => 'वापस लें';

  @override
  String get hide => 'छिपाएँ';

  @override
  String get gotIt => 'ठीक है';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String couldNotSave(String error) {
    return 'सेव नहीं हो सका: $error';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String daysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String durationHours(int hours) {
    return '$hours घंटे';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours घंटे $minutes मिनट';
  }

  @override
  String get greetingMorning => 'सुप्रभात';

  @override
  String get greetingAfternoon => 'नमस्ते';

  @override
  String get greetingEvening => 'शुभ संध्या';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get bandBelow => 'सीमा से कम';

  @override
  String get bandWithin => 'सीमा में';

  @override
  String get bandAbove => 'सीमा से ज़्यादा';

  @override
  String get latestInr => 'ताज़ा INR';

  @override
  String get noReadingsTitle => 'अभी तक कोई INR रीडिंग नहीं';

  @override
  String get noReadingsMessage =>
      'अपनी स्थिति देखने के लिए अपना ताज़ा INR टेस्ट नतीजा जोड़ें।';

  @override
  String get addInr => 'INR जोड़ें';

  @override
  String get addNote => 'नोट जोड़ें';

  @override
  String yourTargetRange(String min, String max) {
    return 'आपकी लक्ष्य सीमा: $min – $max';
  }

  @override
  String get outsideRangeContactDoctor =>
      'आपकी लक्ष्य सीमा से बाहर — अपने डॉक्टर से संपर्क करें।';

  @override
  String inrTestDue(int days) {
    return 'आपका पिछला INR टेस्ट $days दिन पहले हुआ था। शायद नया टेस्ट कराने का समय है।';
  }

  @override
  String trendUp(String diff, String previous, String date) {
    return '$date के $previous से $diff ज़्यादा';
  }

  @override
  String trendDown(String diff, String previous, String date) {
    return '$date के $previous से $diff कम';
  }

  @override
  String trendSame(String previous, String date) {
    return '$date के $previous जितना ही';
  }

  @override
  String gaugeSemantics(String value, String min, String max, String band) {
    return 'INR $value. लक्ष्य सीमा $min से $max. $band.';
  }

  @override
  String get todaysDoses => 'आज की खुराक';

  @override
  String get disclaimerShort =>
      'सिर्फ़ रिकॉर्ड रखने के लिए। खुराक बदलने से पहले हमेशा अपने डॉक्टर से पूछें।';

  @override
  String get gettingStarted => 'शुरुआत करें';

  @override
  String get stepAddInr => 'अपना पिछला INR नतीजा जोड़ें';

  @override
  String get stepMarkDose => 'अपनी पहली खुराक को ली गई के रूप में दर्ज करें';

  @override
  String get backupNudgeTitle => 'आपके रिकॉर्ड सिर्फ़ इसी फ़ोन पर हैं';

  @override
  String get backupNudgeBody =>
      'अगर यह फ़ोन खो जाए या ऐप हटा दिया जाए, तो आपका INR इतिहास और खुराक रिकॉर्ड मिट जाएँगे। ऑनलाइन बैकअप जल्द आ रहा है।';

  @override
  String get noMedicinesTitle => 'अभी कोई दवा नहीं';

  @override
  String get noMedicinesMessage => 'अपनी प्रोफ़ाइल में अपनी दवा जोड़ें।';

  @override
  String doseDueAt(String time) {
    return '$time बजे लेनी है';
  }

  @override
  String get doseNotTakenYet => 'आज अभी नहीं ली';

  @override
  String doseOverdue(String duration) {
    return 'देर हो गई · $duration';
  }

  @override
  String doseMissed(String time) {
    return 'छूट गई · $time बजे लेनी थी। अगर आपने ली है तो अब भी दर्ज कर सकते हैं।';
  }

  @override
  String takenButton(String dose) {
    return 'ले ली: $dose';
  }

  @override
  String get differentDose => 'अलग खुराक?';

  @override
  String get chooseTodaysDose => 'आज की खुराक चुनें';

  @override
  String get chooseADose => 'खुराक चुनें';

  @override
  String markDoseTaken(String dose) {
    return '$dose ली गई दर्ज करें';
  }

  @override
  String doseMarkedTaken(String medicine, String dose) {
    return '$medicine $dose ली गई दर्ज हुई';
  }

  @override
  String takenDoseAt(String dose, String time) {
    return 'ले ली · $dose, $time बजे';
  }

  @override
  String get addInrTitle => 'INR रीडिंग जोड़ें';

  @override
  String get editInrTitle => 'INR रीडिंग बदलें';

  @override
  String get inrValueLabel => 'INR मान';

  @override
  String get inrValueHint => 'जैसे 2.5';

  @override
  String get inrValueError => '0.5 और 10 के बीच का मान डालें।';

  @override
  String get measuredLabel => 'टेस्ट की तारीख';

  @override
  String get saveReading => 'रीडिंग सेव करें';

  @override
  String get areYouSure => 'क्या आप पक्का हैं?';

  @override
  String unusualInr(String value) {
    return '$value एक असामान्य INR मान है। कृपया अपनी रिपोर्ट पर नंबर जाँच लें।';
  }

  @override
  String get checkAgain => 'दोबारा जाँचें';

  @override
  String get saveAnyway => 'फिर भी सेव करें';

  @override
  String inrSaved(String value) {
    return 'INR $value सेव हुआ';
  }

  @override
  String get readingUpdated => 'रीडिंग बदल दी गई';

  @override
  String get readingDeleted => 'रीडिंग मिटा दी गई';

  @override
  String get deleteReading => 'रीडिंग मिटाएँ';

  @override
  String get deleteReadingTitle => 'यह रीडिंग मिटाएँ?';

  @override
  String get deleteReadingMessage =>
      'यह INR रीडिंग आपके इतिहास से हटा दी जाएगी।';

  @override
  String get addNoteTitle => 'नोट जोड़ें';

  @override
  String get editNoteTitle => 'नोट बदलें';

  @override
  String get noteTitleLabel => 'शीर्षक';

  @override
  String get noteTitleHint => 'जैसे नकसीर, नई दवा, खाने में बदलाव';

  @override
  String get noteTitleError => 'कृपया शीर्षक लिखें।';

  @override
  String get noteBodyLabel => 'विवरण (वैकल्पिक)';

  @override
  String get saveNote => 'नोट सेव करें';

  @override
  String get noteSaved => 'नोट सेव हुआ';

  @override
  String get noteUpdated => 'नोट बदल दिया गया';

  @override
  String get noteDeleted => 'नोट मिटा दिया गया';

  @override
  String get deleteNote => 'नोट मिटाएँ';

  @override
  String get deleteNoteTitle => 'यह नोट मिटाएँ?';

  @override
  String get deleteNoteMessage => 'यह नोट आपके इतिहास से हटा दिया जाएगा।';

  @override
  String editDoseTitle(String medicine) {
    return '$medicine की खुराक बदलें';
  }

  @override
  String get doseLabel => 'खुराक';

  @override
  String get takenAtLabel => 'लेने का समय';

  @override
  String get doseUpdated => 'खुराक बदल दी गई';

  @override
  String get doseDeleted => 'खुराक मिटा दी गई';

  @override
  String get deleteDose => 'खुराक मिटाएँ';

  @override
  String get deleteDoseTitle => 'यह खुराक मिटाएँ?';

  @override
  String get deleteDoseMessage =>
      'यह खुराक रिकॉर्ड हटा दिया जाएगा। तब वह दिन छूटा हुआ दिख सकता है।';

  @override
  String get trend => 'रुझान';

  @override
  String get trendEmptyMessage =>
      'रीडिंग जोड़ने के बाद आपका INR रुझान यहाँ दिखेगा।';

  @override
  String get period1m => '1म';

  @override
  String get period3m => '3म';

  @override
  String get period6m => '6म';

  @override
  String get period1y => '1व';

  @override
  String get periodAll => 'सभी';

  @override
  String get timeInRange => 'सीमा में समय';

  @override
  String get readingsCount => 'रीडिंग';

  @override
  String get target => 'लक्ष्य';

  @override
  String get ttrNeedsTwo =>
      'सीमा में समय के लिए इस अवधि में कम से कम 2 रीडिंग चाहिए।';

  @override
  String get ttrExplained =>
      'सीमा में समय एक अनुमान है (Rosendaal तरीका): यह मानता है कि टेस्ट के बीच आपका INR धीरे-धीरे बदला।';

  @override
  String get allReadings => 'सभी रीडिंग';

  @override
  String get noReadingsInPeriod => 'इस अवधि में कोई रीडिंग नहीं';

  @override
  String get chartTapHint => 'रीडिंग देखने के लिए चार्ट पर टैप करें';

  @override
  String chartSemantics(int count, int inRange, String latest) {
    return 'INR चार्ट: $count रीडिंग, $inRange सीमा में। ताज़ा $latest.';
  }

  @override
  String everyDayAt(String time) {
    return 'रोज़ $time बजे';
  }

  @override
  String get noDoseTime => 'खुराक का समय तय नहीं';

  @override
  String doseOptions(String doses) {
    return 'खुराक विकल्प: $doses';
  }

  @override
  String get medsFromProfile =>
      'आपकी दवा और खुराक का समय आपकी प्रोफ़ाइल से आते हैं। इन्हें बदलने के लिए प्रोफ़ाइल बदलें।';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String monthSummary(int taken, int missed) {
    return '$taken दिन ली · $missed छूटी';
  }

  @override
  String get legendTaken => 'ली';

  @override
  String get legendMissed => 'छूटी';

  @override
  String get dayOverdue => 'देर हो गई';

  @override
  String get dayPending => 'अभी नहीं ली';

  @override
  String get dayNotTracked => 'दर्ज नहीं';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterInr => 'INR';

  @override
  String get filterDoses => 'खुराक';

  @override
  String get filterNotes => 'नोट';

  @override
  String get historyEmptyTitle => 'यहाँ अभी कुछ नहीं';

  @override
  String get historyEmptyMessage =>
      'आपकी INR रीडिंग, खुराक और नोट यहाँ दिखेंगे।';

  @override
  String get historyTapHint =>
      'बदलने या मिटाने के लिए किसी एंट्री पर टैप करें।';

  @override
  String historyInr(String value, String band) {
    return 'INR $value · $band';
  }

  @override
  String historyDoseTaken(String medicine, String dose) {
    return '$medicine $dose · ली';
  }

  @override
  String historyDoseMissed(String medicine, String dose) {
    return '$medicine $dose · छूटी';
  }

  @override
  String get setupIntro =>
      'कुछ जानकारी, ताकि ऐप आपकी INR स्थिति दिखा सके और खुराक याद दिला सके।';

  @override
  String get noAccountNeeded =>
      'कोई अकाउंट नहीं चाहिए। आपका डेटा इसी फ़ोन पर रहता है।';

  @override
  String get aboutYou => 'आपके बारे में';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get mobileHint => '10 अंकों का नंबर';

  @override
  String get treatment => 'इलाज';

  @override
  String get medicine => 'दवा';

  @override
  String get medicineHint => 'जैसे Warfarin, Acenocoumarol';

  @override
  String get dailyDoseTime => 'रोज़ की खुराक का समय';

  @override
  String get chooseATime => 'समय चुनें';

  @override
  String get doctor => 'डॉक्टर';

  @override
  String get inrTargetRange => 'INR लक्ष्य सीमा';

  @override
  String get useDoctorRange => 'वही सीमा रखें जो आपके डॉक्टर ने बताई है।';

  @override
  String get saveAndContinue => 'सेव करें और आगे बढ़ें';

  @override
  String get fillAllFields => 'कृपया सभी जानकारी भरें।';

  @override
  String get invalidMobile => 'सही 10 अंकों का मोबाइल नंबर डालें।';

  @override
  String get profileSaved => 'प्रोफ़ाइल सेव हुई';

  @override
  String get notSet => 'तय नहीं';

  @override
  String get language => 'भाषा';

  @override
  String get languageSystem => 'फ़ोन की भाषा';

  @override
  String get yourData => 'आपका डेटा';

  @override
  String get dataOnlyOnPhone =>
      'आपका डेटा सिर्फ़ इसी फ़ोन पर है। अगर ऐप हटा दिया जाए या फ़ोन खो जाए, तो इसे वापस नहीं पाया जा सकता।';

  @override
  String get deleteAllData => 'इस फ़ोन से सारा डेटा मिटाएँ';

  @override
  String get deleteAllTitle => 'सारा डेटा मिटाएँ?';

  @override
  String get deleteAllMessage =>
      'इससे आपकी प्रोफ़ाइल, INR रीडिंग, दवा रिकॉर्ड और नोट इस फ़ोन से हमेशा के लिए मिट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get deleteEverything => 'सब कुछ मिटाएँ';

  @override
  String get welcomeTagline =>
      'अपना INR और warfarin की खुराक एक ही जगह दर्ज करें।';

  @override
  String get featureInrTitle => 'जानें आपका INR कहाँ है';

  @override
  String get featureInrText => 'हर रीडिंग को अपनी लक्ष्य सीमा के साथ देखें।';

  @override
  String get featureDoseTitle => 'कोई खुराक न भूलें';

  @override
  String get featureDoseText =>
      'रोज़ की खुराक एक टैप में दर्ज करें और पूरा महीना देखें।';

  @override
  String get featureNotesTitle => 'डॉक्टर के लिए नोट रखें';

  @override
  String get featureNotesText =>
      'लक्षण, खून आना, खाने में बदलाव और बहुत कुछ दर्ज करें।';

  @override
  String get disclaimerLong =>
      'यह ऐप सिर्फ़ रिकॉर्ड रखने के लिए है। यह डॉक्टर की सलाह की जगह नहीं लेता — खुराक बदलने से पहले हमेशा अपने डॉक्टर से पूछें।';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get medsOverline => 'आपकी दवा और खुराक';

  @override
  String get todaysDose => 'आज की खुराक';

  @override
  String get doseOptionsTitle => 'खुराक के विकल्प';

  @override
  String adherenceSemantics(String percent) {
    return 'इस महीने $percent खुराक ली गई';
  }

  @override
  String monthSoFar(String month) {
    return '$month अब तक';
  }

  @override
  String get currentStreak => 'लगातार दिन';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get changeLabel => 'बदलाव';

  @override
  String sinceDate(String date) {
    return '$date से';
  }

  @override
  String get timeInRange3m => 'रेंज में · 3M';

  @override
  String daysSinceTest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दिन जाँच को',
      one: 'दिन जाँच को',
    );
    return '$_temp0';
  }

  @override
  String get thisWeek => 'यह हफ़्ता';

  @override
  String dosesTakenOf(int taken, int total) {
    return '$total में से $taken ली गईं';
  }

  @override
  String get targetRangeLegend => 'लक्ष्य रेंज';

  @override
  String get inrOverline => 'आपका ट्रेंड';

  @override
  String get inrTitle => 'INR रीडिंग';

  @override
  String latestOn(String date) {
    return 'ताज़ा · $date';
  }

  @override
  String get tapToEdit => 'बदलने के लिए टैप करें';

  @override
  String get hasNote => 'नोट है';

  @override
  String get historyOverline => 'रीडिंग, खुराक और नोट';

  @override
  String get timeLabel => 'समय';

  @override
  String targetShort(String min, String max) {
    return 'लक्ष्य $min–$max';
  }

  @override
  String get inrNoteLabel => 'नोट (वैकल्पिक)';

  @override
  String get inrNoteHint => 'जैसे खुराक छूटी, नई दवा';

  @override
  String get about => 'ऐप के बारे में';

  @override
  String get openSourceLicences => 'ओपन-सोर्स लाइसेंस';

  @override
  String builtBy(String name) {
    return '$name द्वारा बनाया गया';
  }

  @override
  String get languageSystemShort => 'फ़ोन';

  @override
  String get themeSection => 'थीम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get otherDose => 'अन्य खुराक';

  @override
  String get enterDoseTitle => 'खुराक लिखें';

  @override
  String get doseMgLabel => 'खुराक (mg)';

  @override
  String get doseInvalid =>
      '0.25 से 20 mg के बीच खुराक लिखें, 0.25 के अंतर में';

  @override
  String get addToDoseOptions => 'मेरे खुराक विकल्पों में जोड़ें';

  @override
  String get useDose => 'यह खुराक चुनें';

  @override
  String get editDoseOptionsTitle => 'आपके खुराक विकल्प';

  @override
  String get doseOptionsHelp =>
      'डॉक्टर द्वारा बताई गई हर खुराक जोड़ें। खुराक दर्ज करते समय ये जल्दी चुनने के लिए दिखेंगी।';

  @override
  String get addDose => 'जोड़ें';

  @override
  String removeDose(String dose) {
    return '$dose हटाएँ';
  }

  @override
  String get keepOneDose => 'कम से कम एक खुराक रखें।';

  @override
  String get doseOptionsSaved => 'खुराक विकल्प सेव हो गए';

  @override
  String get reminderChannelName => 'खुराक रिमाइंडर';

  @override
  String get reminderChannelDescription => 'रोज़ की खुराक के समय रिमाइंडर।';

  @override
  String reminderTitle(String medicine) {
    return '$medicine लेने का समय';
  }

  @override
  String reminderBody(String dose) {
    return '$dose लें और \'ले ली\' दबाएँ।';
  }

  @override
  String get reminderBodyNoDose => 'खुराक दर्ज करने के लिए ऐप खोलें।';

  @override
  String followUpTitle(String medicine) {
    return 'क्या आपने $medicine ले ली?';
  }

  @override
  String followUpBody(String time) {
    return 'यह $time बजे लेनी थी।';
  }

  @override
  String get snoozeAction => '15 मिनट बाद';

  @override
  String get remindersSection => 'रिमाइंडर';

  @override
  String get doseReminderSwitch => 'रोज़ खुराक का रिमाइंडर';

  @override
  String doseReminderHelp(String time) {
    return 'हर दिन $time बजे';
  }

  @override
  String get followUpSwitch => '1 घंटे बाद फिर याद दिलाएँ';

  @override
  String get followUpHelp => 'सिर्फ़ तब, जब खुराक दर्ज न हुई हो';

  @override
  String get batteryHint =>
      'अगर रिमाइंडर न आएँ, तो फ़ोन की सेटिंग में INR साथी की बैटरी उपयोग को \"Unrestricted\" (बिना रोक) पर रखें।';

  @override
  String get notificationsBlockedTitle => 'रिमाइंडर बंद हैं';

  @override
  String get notificationsBlockedBody =>
      'नोटिफ़िकेशन की अनुमति दें, ताकि INR साथी आपको खुराक याद दिला सके।';

  @override
  String get exactAlarmsBlockedTitle => 'रिमाइंडर देर से आ सकते हैं';

  @override
  String get exactAlarmsBlockedBody =>
      'INR साथी के लिए \"Alarms & reminders\" चालू करें, ताकि रिमाइंडर समय पर आएँ।';

  @override
  String get allowAction => 'अनुमति दें';

  @override
  String get entryLockedNotice =>
      'एंट्री सेव करने के 24 घंटे तक ही बदली जा सकती है। आपका रिकॉर्ड भरोसेमंद रहे, इसलिए यह एंट्री अब लॉक है।';

  @override
  String editableUntil(String time) {
    return 'आप इसे $time तक बदल सकते हैं';
  }

  @override
  String get entryNowLocked =>
      'यह एंट्री अब लॉक हो गई है और बदली नहीं जा सकती।';

  @override
  String get viewInrTitle => 'INR रीडिंग';

  @override
  String viewDoseTitle(String medicine) {
    return '$medicine की खुराक';
  }

  @override
  String get viewNoteTitle => 'नोट';

  @override
  String get savedOnLabel => 'सेव किया';

  @override
  String get close => 'बंद करें';
}
