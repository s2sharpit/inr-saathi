// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'INR Saathi';

  @override
  String get tabToday => 'Today';

  @override
  String get tabInr => 'INR';

  @override
  String get tabMeds => 'Meds';

  @override
  String get tabHistory => 'History';

  @override
  String get medicinesTitle => 'Medicines';

  @override
  String get profile => 'Profile';

  @override
  String get setUpProfile => 'Set up your profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get openProfile => 'Open profile';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get undo => 'Undo';

  @override
  String get hide => 'Hide';

  @override
  String get gotIt => 'Got it';

  @override
  String get saveChanges => 'Save changes';

  @override
  String couldNotSave(String error) {
    return 'Could not save: $error';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get bandBelow => 'Below range';

  @override
  String get bandWithin => 'In range';

  @override
  String get bandAbove => 'Above range';

  @override
  String get latestInr => 'Latest INR';

  @override
  String get noReadingsTitle => 'No INR readings yet';

  @override
  String get noReadingsMessage =>
      'Add your latest INR test result to see where you stand.';

  @override
  String get addInr => 'Add INR';

  @override
  String get addNote => 'Add note';

  @override
  String yourTargetRange(String min, String max) {
    return 'Your target range: $min – $max';
  }

  @override
  String get outsideRangeContactDoctor =>
      'Outside your target range — contact your doctor.';

  @override
  String inrTestDue(int days) {
    return 'Your last INR test was $days days ago. It may be time for a new test.';
  }

  @override
  String trendUp(String diff, String previous, String date) {
    return 'Up $diff from $previous on $date';
  }

  @override
  String trendDown(String diff, String previous, String date) {
    return 'Down $diff from $previous on $date';
  }

  @override
  String trendSame(String previous, String date) {
    return 'Same as $previous on $date';
  }

  @override
  String gaugeSemantics(String value, String min, String max, String band) {
    return 'INR $value. Target range $min to $max. $band.';
  }

  @override
  String get todaysDoses => 'Today\'s doses';

  @override
  String get disclaimerShort =>
      'For tracking only. Always ask your doctor before changing your dose.';

  @override
  String get gettingStarted => 'Getting started';

  @override
  String get stepAddInr => 'Add your last INR result';

  @override
  String get stepMarkDose => 'Mark your first dose as taken';

  @override
  String get backupNudgeTitle => 'Your records are only on this phone';

  @override
  String get backupNudgeBody =>
      'If you lose this phone or uninstall the app, your INR history and dose records will be lost. Online backup is coming soon.';

  @override
  String get noMedicinesTitle => 'No medicines yet';

  @override
  String get noMedicinesMessage => 'Add your medicine in your profile.';

  @override
  String doseDueAt(String time) {
    return 'Due at $time';
  }

  @override
  String get doseNotTakenYet => 'Not taken yet today';

  @override
  String doseOverdue(String duration) {
    return 'Overdue · $duration';
  }

  @override
  String doseMissed(String time) {
    return 'Missed · was due at $time. You can still mark it if you took it.';
  }

  @override
  String takenButton(String dose) {
    return 'Taken: $dose';
  }

  @override
  String get differentDose => 'Different dose?';

  @override
  String get chooseTodaysDose => 'Choose today\'s dose';

  @override
  String get chooseADose => 'Choose a dose';

  @override
  String markDoseTaken(String dose) {
    return 'Mark $dose as taken';
  }

  @override
  String doseMarkedTaken(String medicine, String dose) {
    return '$medicine $dose marked as taken';
  }

  @override
  String takenDoseAt(String dose, String time) {
    return 'Taken · $dose at $time';
  }

  @override
  String get addInrTitle => 'Add INR reading';

  @override
  String get editInrTitle => 'Edit INR reading';

  @override
  String get inrValueLabel => 'INR value';

  @override
  String get inrValueHint => 'e.g. 2.5';

  @override
  String get inrValueError => 'Enter a value between 0.5 and 10.';

  @override
  String get measuredLabel => 'Tested on';

  @override
  String get saveReading => 'Save reading';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String unusualInr(String value) {
    return '$value is an unusual INR value. Please check the number on your report.';
  }

  @override
  String get checkAgain => 'Check again';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String inrSaved(String value) {
    return 'INR $value saved';
  }

  @override
  String get readingUpdated => 'Reading updated';

  @override
  String get readingDeleted => 'Reading deleted';

  @override
  String get deleteReading => 'Delete reading';

  @override
  String get deleteReadingTitle => 'Delete this reading?';

  @override
  String get deleteReadingMessage =>
      'This INR reading will be removed from your history.';

  @override
  String get addNoteTitle => 'Add note';

  @override
  String get editNoteTitle => 'Edit note';

  @override
  String get noteTitleLabel => 'Title';

  @override
  String get noteTitleHint => 'e.g. Nosebleed, new medicine, diet change';

  @override
  String get noteTitleError => 'Please add a title.';

  @override
  String get noteBodyLabel => 'Details (optional)';

  @override
  String get saveNote => 'Save note';

  @override
  String get noteSaved => 'Note saved';

  @override
  String get noteUpdated => 'Note updated';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get deleteNoteTitle => 'Delete this note?';

  @override
  String get deleteNoteMessage =>
      'This note will be removed from your history.';

  @override
  String editDoseTitle(String medicine) {
    return 'Edit $medicine dose';
  }

  @override
  String get doseLabel => 'Dose';

  @override
  String get takenAtLabel => 'Taken at';

  @override
  String get doseUpdated => 'Dose updated';

  @override
  String get doseDeleted => 'Dose deleted';

  @override
  String get deleteDose => 'Delete dose';

  @override
  String get deleteDoseTitle => 'Delete this dose?';

  @override
  String get deleteDoseMessage =>
      'This dose record will be removed. The day may then show as missed.';

  @override
  String get trend => 'Trend';

  @override
  String get trendEmptyMessage =>
      'Your INR trend appears here once you add readings.';

  @override
  String get period1m => '1M';

  @override
  String get period3m => '3M';

  @override
  String get period6m => '6M';

  @override
  String get period1y => '1Y';

  @override
  String get periodAll => 'All';

  @override
  String get timeInRange => 'Time in range';

  @override
  String get readingsCount => 'Readings';

  @override
  String get target => 'Target';

  @override
  String get ttrNeedsTwo =>
      'Time in range needs at least 2 readings in this period.';

  @override
  String get ttrExplained =>
      'Time in range is an estimate (Rosendaal method): it assumes your INR changed steadily between tests.';

  @override
  String get allReadings => 'All readings';

  @override
  String get noReadingsInPeriod => 'No readings in this period';

  @override
  String get chartTapHint => 'Tap the chart to see a reading';

  @override
  String chartSemantics(int count, int inRange, String latest) {
    return 'INR chart: $count readings, $inRange in range. Latest $latest.';
  }

  @override
  String everyDayAt(String time) {
    return 'Every day at $time';
  }

  @override
  String get noDoseTime => 'No dose time set';

  @override
  String doseOptions(String doses) {
    return 'Dose options: $doses';
  }

  @override
  String get medsFromProfile =>
      'Your medicine and dose time come from your profile. Edit your profile to change them.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String monthSummary(int taken, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      taken,
      locale: localeName,
      other: '$taken days taken',
      one: '1 day taken',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed missed',
      one: '1 missed',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get legendTaken => 'Taken';

  @override
  String get legendMissed => 'Missed';

  @override
  String get dayOverdue => 'Overdue';

  @override
  String get dayPending => 'Not taken yet';

  @override
  String get dayNotTracked => 'Not tracked';

  @override
  String get filterAll => 'All';

  @override
  String get filterInr => 'INR';

  @override
  String get filterDoses => 'Doses';

  @override
  String get filterNotes => 'Notes';

  @override
  String get historyEmptyTitle => 'Nothing here yet';

  @override
  String get historyEmptyMessage =>
      'Your INR readings, doses and notes will appear here.';

  @override
  String get historyTapHint => 'Tap an entry to edit or delete it.';

  @override
  String historyInr(String value, String band) {
    return 'INR $value · $band';
  }

  @override
  String historyDoseTaken(String medicine, String dose) {
    return '$medicine $dose · Taken';
  }

  @override
  String historyDoseMissed(String medicine, String dose) {
    return '$medicine $dose · Missed';
  }

  @override
  String get setupIntro =>
      'A few details so the app can show your INR status and remind you about your doses.';

  @override
  String get noAccountNeeded =>
      'No account needed. Your data stays on this phone.';

  @override
  String get aboutYou => 'About you';

  @override
  String get fullName => 'Full name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get mobileHint => '10-digit number';

  @override
  String get treatment => 'Treatment';

  @override
  String get medicine => 'Medicine';

  @override
  String get medicineHint => 'e.g. Warfarin, Acenocoumarol';

  @override
  String get dailyDoseTime => 'Daily dose time';

  @override
  String get chooseATime => 'Choose a time';

  @override
  String get doctor => 'Doctor';

  @override
  String get inrTargetRange => 'INR target range';

  @override
  String get useDoctorRange => 'Use the range your doctor gave you.';

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get fillAllFields => 'Please fill in all fields.';

  @override
  String get invalidMobile => 'Enter a valid 10-digit mobile number.';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get notSet => 'Not set';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone\'s language';

  @override
  String get yourData => 'Your data';

  @override
  String get dataOnlyOnPhone =>
      'Your data is stored only on this phone. If you uninstall the app or lose the phone, it cannot be recovered.';

  @override
  String get deleteAllData => 'Delete all data on this phone';

  @override
  String get deleteAllTitle => 'Delete all data?';

  @override
  String get deleteAllMessage =>
      'This permanently deletes your profile, INR readings, medication logs and notes from this device. This cannot be undone.';

  @override
  String get deleteEverything => 'Delete everything';

  @override
  String get welcomeTagline =>
      'Track your INR and warfarin doses in one place.';

  @override
  String get featureInrTitle => 'Know where your INR stands';

  @override
  String get featureInrText =>
      'See every reading against your own target range.';

  @override
  String get featureDoseTitle => 'Never lose track of a dose';

  @override
  String get featureDoseText =>
      'Mark each day\'s dose in one tap and see your month.';

  @override
  String get featureNotesTitle => 'Keep notes for your doctor';

  @override
  String get featureNotesText =>
      'Record symptoms, bleeding, diet changes and more.';

  @override
  String get disclaimerLong =>
      'This app is for tracking only. It does not replace medical advice — always ask your doctor before changing your dose.';

  @override
  String get getStarted => 'Get started';

  @override
  String get medsOverline => 'Your medicine and doses';

  @override
  String get todaysDose => 'Today\'s dose';

  @override
  String get doseOptionsTitle => 'Dose options';

  @override
  String adherenceSemantics(String percent) {
    return '$percent of this month\'s doses taken';
  }

  @override
  String monthSoFar(String month) {
    return '$month so far';
  }

  @override
  String get currentStreak => 'Current streak';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get changeLabel => 'Change';

  @override
  String sinceDate(String date) {
    return 'since $date';
  }

  @override
  String get timeInRange3m => 'In range · 3M';

  @override
  String daysSinceTest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days since test',
      one: 'day since test',
    );
    return '$_temp0';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String dosesTakenOf(int taken, int total) {
    return '$taken of $total taken';
  }

  @override
  String get targetRangeLegend => 'Target range';

  @override
  String get inrOverline => 'Your trend';

  @override
  String get inrTitle => 'INR readings';

  @override
  String latestOn(String date) {
    return 'Latest · $date';
  }

  @override
  String get tapToEdit => 'Tap to edit';

  @override
  String get hasNote => 'Has a note';

  @override
  String get historyOverline => 'Readings, doses and notes';

  @override
  String get timeLabel => 'Time';

  @override
  String targetShort(String min, String max) {
    return 'Target $min–$max';
  }

  @override
  String get inrNoteLabel => 'Note (optional)';

  @override
  String get inrNoteHint => 'e.g. Missed a dose, new medicine';

  @override
  String get about => 'About';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String builtBy(String name) {
    return 'Built by $name';
  }

  @override
  String get languageSystemShort => 'Phone';

  @override
  String get themeSection => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get otherDose => 'Other dose';

  @override
  String get enterDoseTitle => 'Enter dose';

  @override
  String get doseMgLabel => 'Dose (mg)';

  @override
  String get doseInvalid => 'Enter a dose from 0.25 to 20 mg, in steps of 0.25';

  @override
  String get addToDoseOptions => 'Add to my dose options';

  @override
  String get useDose => 'Use this dose';

  @override
  String get editDoseOptionsTitle => 'Your dose options';

  @override
  String get doseOptionsHelp =>
      'Add every dose your doctor has prescribed. They show as quick choices when you mark a dose.';

  @override
  String get addDose => 'Add';

  @override
  String removeDose(String dose) {
    return 'Remove $dose';
  }

  @override
  String get keepOneDose => 'Keep at least one dose.';

  @override
  String get doseOptionsSaved => 'Dose options saved';

  @override
  String get reminderChannelName => 'Dose reminders';

  @override
  String get reminderChannelDescription =>
      'A reminder at your daily dose time.';

  @override
  String reminderTitle(String medicine) {
    return 'Time for your $medicine';
  }

  @override
  String reminderBody(String dose) {
    return 'Take $dose and tap Taken.';
  }

  @override
  String get reminderBodyNoDose => 'Open the app to mark your dose.';

  @override
  String followUpTitle(String medicine) {
    return 'Did you take your $medicine?';
  }

  @override
  String followUpBody(String time) {
    return 'It was due at $time.';
  }

  @override
  String get snoozeAction => 'Snooze 15 min';

  @override
  String get remindersSection => 'Reminders';

  @override
  String get doseReminderSwitch => 'Daily dose reminder';

  @override
  String doseReminderHelp(String time) {
    return 'Every day at $time';
  }

  @override
  String get followUpSwitch => 'Remind again after 1 hour';

  @override
  String get followUpHelp => 'Only if the dose isn\'t marked yet';

  @override
  String get batteryHint =>
      'If reminders don\'t arrive, set battery usage for INR Saathi to \"Unrestricted\" in phone settings.';

  @override
  String get notificationsBlockedTitle => 'Reminders are off';

  @override
  String get notificationsBlockedBody =>
      'Allow notifications so INR Saathi can remind you to take your dose.';

  @override
  String get exactAlarmsBlockedTitle => 'Reminders may come late';

  @override
  String get exactAlarmsBlockedBody =>
      'Turn on \"Alarms & reminders\" for INR Saathi so reminders come on time.';

  @override
  String get allowAction => 'Allow';

  @override
  String get entryLockedNotice =>
      'Entries can be changed for 24 hours after saving. This one is locked to keep your history reliable.';

  @override
  String editableUntil(String time) {
    return 'You can change this until $time';
  }

  @override
  String get entryNowLocked =>
      'This entry is now locked and can\'t be changed.';

  @override
  String get viewInrTitle => 'INR reading';

  @override
  String viewDoseTitle(String medicine) {
    return '$medicine dose';
  }

  @override
  String get viewNoteTitle => 'Note';

  @override
  String get savedOnLabel => 'Saved on';

  @override
  String get close => 'Close';
}
