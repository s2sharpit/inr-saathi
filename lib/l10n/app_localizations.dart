import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'INR Saathi'**
  String get appName;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabInr.
  ///
  /// In en, this message translates to:
  /// **'INR'**
  String get tabInr;

  /// No description provided for @tabMeds.
  ///
  /// In en, this message translates to:
  /// **'Meds'**
  String get tabMeds;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @medicinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicinesTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @setUpProfile.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get setUpProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String couldNotSave(String error);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @bandBelow.
  ///
  /// In en, this message translates to:
  /// **'Below range'**
  String get bandBelow;

  /// No description provided for @bandWithin.
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get bandWithin;

  /// No description provided for @bandAbove.
  ///
  /// In en, this message translates to:
  /// **'Above range'**
  String get bandAbove;

  /// No description provided for @latestInr.
  ///
  /// In en, this message translates to:
  /// **'Latest INR'**
  String get latestInr;

  /// No description provided for @noReadingsTitle.
  ///
  /// In en, this message translates to:
  /// **'No INR readings yet'**
  String get noReadingsTitle;

  /// No description provided for @noReadingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your latest INR test result to see where you stand.'**
  String get noReadingsMessage;

  /// No description provided for @addInr.
  ///
  /// In en, this message translates to:
  /// **'Add INR'**
  String get addInr;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNote;

  /// No description provided for @yourTargetRange.
  ///
  /// In en, this message translates to:
  /// **'Your target range: {min} – {max}'**
  String yourTargetRange(String min, String max);

  /// No description provided for @outsideRangeContactDoctor.
  ///
  /// In en, this message translates to:
  /// **'Outside your target range — contact your doctor.'**
  String get outsideRangeContactDoctor;

  /// No description provided for @inrTestDue.
  ///
  /// In en, this message translates to:
  /// **'Your last INR test was {days} days ago. It may be time for a new test.'**
  String inrTestDue(int days);

  /// No description provided for @trendUp.
  ///
  /// In en, this message translates to:
  /// **'Up {diff} from {previous} on {date}'**
  String trendUp(String diff, String previous, String date);

  /// No description provided for @trendDown.
  ///
  /// In en, this message translates to:
  /// **'Down {diff} from {previous} on {date}'**
  String trendDown(String diff, String previous, String date);

  /// No description provided for @trendSame.
  ///
  /// In en, this message translates to:
  /// **'Same as {previous} on {date}'**
  String trendSame(String previous, String date);

  /// No description provided for @gaugeSemantics.
  ///
  /// In en, this message translates to:
  /// **'INR {value}. Target range {min} to {max}. {band}.'**
  String gaugeSemantics(String value, String min, String max, String band);

  /// No description provided for @todaysDoses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s doses'**
  String get todaysDoses;

  /// No description provided for @disclaimerShort.
  ///
  /// In en, this message translates to:
  /// **'For tracking only. Always ask your doctor before changing your dose.'**
  String get disclaimerShort;

  /// No description provided for @gettingStarted.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get gettingStarted;

  /// No description provided for @stepAddInr.
  ///
  /// In en, this message translates to:
  /// **'Add your last INR result'**
  String get stepAddInr;

  /// No description provided for @stepMarkDose.
  ///
  /// In en, this message translates to:
  /// **'Mark your first dose as taken'**
  String get stepMarkDose;

  /// No description provided for @backupNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your records are only on this phone'**
  String get backupNudgeTitle;

  /// No description provided for @backupNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'If you lose this phone or uninstall the app, your INR history and dose records will be lost. Online backup is coming soon.'**
  String get backupNudgeBody;

  /// No description provided for @noMedicinesTitle.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet'**
  String get noMedicinesTitle;

  /// No description provided for @noMedicinesMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your medicine in your profile.'**
  String get noMedicinesMessage;

  /// No description provided for @doseDueAt.
  ///
  /// In en, this message translates to:
  /// **'Due at {time}'**
  String doseDueAt(String time);

  /// No description provided for @doseNotTakenYet.
  ///
  /// In en, this message translates to:
  /// **'Not taken yet today'**
  String get doseNotTakenYet;

  /// No description provided for @doseOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {duration}'**
  String doseOverdue(String duration);

  /// No description provided for @doseMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed · was due at {time}. You can still mark it if you took it.'**
  String doseMissed(String time);

  /// No description provided for @takenButton.
  ///
  /// In en, this message translates to:
  /// **'Taken: {dose}'**
  String takenButton(String dose);

  /// No description provided for @differentDose.
  ///
  /// In en, this message translates to:
  /// **'Different dose?'**
  String get differentDose;

  /// No description provided for @chooseTodaysDose.
  ///
  /// In en, this message translates to:
  /// **'Choose today\'s dose'**
  String get chooseTodaysDose;

  /// No description provided for @chooseADose.
  ///
  /// In en, this message translates to:
  /// **'Choose a dose'**
  String get chooseADose;

  /// No description provided for @markDoseTaken.
  ///
  /// In en, this message translates to:
  /// **'Mark {dose} as taken'**
  String markDoseTaken(String dose);

  /// No description provided for @doseMarkedTaken.
  ///
  /// In en, this message translates to:
  /// **'{medicine} {dose} marked as taken'**
  String doseMarkedTaken(String medicine, String dose);

  /// No description provided for @takenDoseAt.
  ///
  /// In en, this message translates to:
  /// **'Taken · {dose} at {time}'**
  String takenDoseAt(String dose, String time);

  /// No description provided for @addInrTitle.
  ///
  /// In en, this message translates to:
  /// **'Add INR reading'**
  String get addInrTitle;

  /// No description provided for @editInrTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit INR reading'**
  String get editInrTitle;

  /// No description provided for @inrValueLabel.
  ///
  /// In en, this message translates to:
  /// **'INR value'**
  String get inrValueLabel;

  /// No description provided for @inrValueHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.5'**
  String get inrValueHint;

  /// No description provided for @inrValueError.
  ///
  /// In en, this message translates to:
  /// **'Enter a value between 0.5 and 10.'**
  String get inrValueError;

  /// No description provided for @measuredLabel.
  ///
  /// In en, this message translates to:
  /// **'Tested on'**
  String get measuredLabel;

  /// No description provided for @saveReading.
  ///
  /// In en, this message translates to:
  /// **'Save reading'**
  String get saveReading;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @unusualInr.
  ///
  /// In en, this message translates to:
  /// **'{value} is an unusual INR value. Please check the number on your report.'**
  String unusualInr(String value);

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @inrSaved.
  ///
  /// In en, this message translates to:
  /// **'INR {value} saved'**
  String inrSaved(String value);

  /// No description provided for @readingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reading updated'**
  String get readingUpdated;

  /// No description provided for @readingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reading deleted'**
  String get readingDeleted;

  /// No description provided for @deleteReading.
  ///
  /// In en, this message translates to:
  /// **'Delete reading'**
  String get deleteReading;

  /// No description provided for @deleteReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this reading?'**
  String get deleteReadingTitle;

  /// No description provided for @deleteReadingMessage.
  ///
  /// In en, this message translates to:
  /// **'This INR reading will be removed from your history.'**
  String get deleteReadingMessage;

  /// No description provided for @addNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNoteTitle;

  /// No description provided for @editNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNoteTitle;

  /// No description provided for @noteTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteTitleLabel;

  /// No description provided for @noteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nosebleed, new medicine, diet change'**
  String get noteTitleHint;

  /// No description provided for @noteTitleError.
  ///
  /// In en, this message translates to:
  /// **'Please add a title.'**
  String get noteTitleError;

  /// No description provided for @noteBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get noteBodyLabel;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get noteSaved;

  /// No description provided for @noteUpdated.
  ///
  /// In en, this message translates to:
  /// **'Note updated'**
  String get noteUpdated;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNote;

  /// No description provided for @deleteNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get deleteNoteTitle;

  /// No description provided for @deleteNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'This note will be removed from your history.'**
  String get deleteNoteMessage;

  /// No description provided for @editDoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {medicine} dose'**
  String editDoseTitle(String medicine);

  /// No description provided for @doseLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get doseLabel;

  /// No description provided for @takenAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken at'**
  String get takenAtLabel;

  /// No description provided for @doseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Dose updated'**
  String get doseUpdated;

  /// No description provided for @doseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Dose deleted'**
  String get doseDeleted;

  /// No description provided for @deleteDose.
  ///
  /// In en, this message translates to:
  /// **'Delete dose'**
  String get deleteDose;

  /// No description provided for @deleteDoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this dose?'**
  String get deleteDoseTitle;

  /// No description provided for @deleteDoseMessage.
  ///
  /// In en, this message translates to:
  /// **'This dose record will be removed. The day may then show as missed.'**
  String get deleteDoseMessage;

  /// No description provided for @trend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get trend;

  /// No description provided for @trendEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your INR trend appears here once you add readings.'**
  String get trendEmptyMessage;

  /// No description provided for @period1m.
  ///
  /// In en, this message translates to:
  /// **'1M'**
  String get period1m;

  /// No description provided for @period3m.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get period3m;

  /// No description provided for @period6m.
  ///
  /// In en, this message translates to:
  /// **'6M'**
  String get period6m;

  /// No description provided for @period1y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get period1y;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get periodAll;

  /// No description provided for @timeInRange.
  ///
  /// In en, this message translates to:
  /// **'Time in range'**
  String get timeInRange;

  /// No description provided for @readingsCount.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get readingsCount;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @ttrNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Time in range needs at least 2 readings in this period.'**
  String get ttrNeedsTwo;

  /// No description provided for @ttrExplained.
  ///
  /// In en, this message translates to:
  /// **'Time in range is an estimate (Rosendaal method): it assumes your INR changed steadily between tests.'**
  String get ttrExplained;

  /// No description provided for @allReadings.
  ///
  /// In en, this message translates to:
  /// **'All readings'**
  String get allReadings;

  /// No description provided for @noReadingsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No readings in this period'**
  String get noReadingsInPeriod;

  /// No description provided for @chartTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the chart to see a reading'**
  String get chartTapHint;

  /// No description provided for @chartSemantics.
  ///
  /// In en, this message translates to:
  /// **'INR chart: {count} readings, {inRange} in range. Latest {latest}.'**
  String chartSemantics(int count, int inRange, String latest);

  /// No description provided for @everyDayAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String everyDayAt(String time);

  /// No description provided for @noDoseTime.
  ///
  /// In en, this message translates to:
  /// **'No dose time set'**
  String get noDoseTime;

  /// No description provided for @doseOptions.
  ///
  /// In en, this message translates to:
  /// **'Dose options: {doses}'**
  String doseOptions(String doses);

  /// No description provided for @medsFromProfile.
  ///
  /// In en, this message translates to:
  /// **'Your medicine and dose time come from your profile. Edit your profile to change them.'**
  String get medsFromProfile;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @monthSummary.
  ///
  /// In en, this message translates to:
  /// **'{taken, plural, =1{1 day taken} other{{taken} days taken}} · {missed, plural, =1{1 missed} other{{missed} missed}}'**
  String monthSummary(int taken, int missed);

  /// No description provided for @legendTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get legendTaken;

  /// No description provided for @legendMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get legendMissed;

  /// No description provided for @dayOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dayOverdue;

  /// No description provided for @dayPending.
  ///
  /// In en, this message translates to:
  /// **'Not taken yet'**
  String get dayPending;

  /// No description provided for @dayNotTracked.
  ///
  /// In en, this message translates to:
  /// **'Not tracked'**
  String get dayNotTracked;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterInr.
  ///
  /// In en, this message translates to:
  /// **'INR'**
  String get filterInr;

  /// No description provided for @filterDoses.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get filterDoses;

  /// No description provided for @filterNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get filterNotes;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your INR readings, doses and notes will appear here.'**
  String get historyEmptyMessage;

  /// No description provided for @historyTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an entry to edit or delete it.'**
  String get historyTapHint;

  /// No description provided for @historyInr.
  ///
  /// In en, this message translates to:
  /// **'INR {value} · {band}'**
  String historyInr(String value, String band);

  /// No description provided for @historyDoseTaken.
  ///
  /// In en, this message translates to:
  /// **'{medicine} {dose} · Taken'**
  String historyDoseTaken(String medicine, String dose);

  /// No description provided for @historyDoseMissed.
  ///
  /// In en, this message translates to:
  /// **'{medicine} {dose} · Missed'**
  String historyDoseMissed(String medicine, String dose);

  /// No description provided for @setupIntro.
  ///
  /// In en, this message translates to:
  /// **'A few details so the app can show your INR status and remind you about your doses.'**
  String get setupIntro;

  /// No description provided for @noAccountNeeded.
  ///
  /// In en, this message translates to:
  /// **'No account needed. Your data stays on this phone.'**
  String get noAccountNeeded;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit number'**
  String get mobileHint;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get treatment;

  /// No description provided for @medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicine;

  /// No description provided for @medicineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Warfarin, Acenocoumarol'**
  String get medicineHint;

  /// No description provided for @dailyDoseTime.
  ///
  /// In en, this message translates to:
  /// **'Daily dose time'**
  String get dailyDoseTime;

  /// No description provided for @chooseATime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseATime;

  /// No description provided for @doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// No description provided for @inrTargetRange.
  ///
  /// In en, this message translates to:
  /// **'INR target range'**
  String get inrTargetRange;

  /// No description provided for @useDoctorRange.
  ///
  /// In en, this message translates to:
  /// **'Use the range your doctor gave you.'**
  String get useDoctorRange;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields.'**
  String get fillAllFields;

  /// No description provided for @invalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get invalidMobile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get languageSystem;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @dataOnlyOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored only on this phone. If you uninstall the app or lose the phone, it cannot be recovered.'**
  String get dataOnlyOnPhone;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data on this phone'**
  String get deleteAllData;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, INR readings, medication logs and notes from this device. This cannot be undone.'**
  String get deleteAllMessage;

  /// No description provided for @deleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteEverything;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Track your INR and warfarin doses in one place.'**
  String get welcomeTagline;

  /// No description provided for @featureInrTitle.
  ///
  /// In en, this message translates to:
  /// **'Know where your INR stands'**
  String get featureInrTitle;

  /// No description provided for @featureInrText.
  ///
  /// In en, this message translates to:
  /// **'See every reading against your own target range.'**
  String get featureInrText;

  /// No description provided for @featureDoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Never lose track of a dose'**
  String get featureDoseTitle;

  /// No description provided for @featureDoseText.
  ///
  /// In en, this message translates to:
  /// **'Mark each day\'s dose in one tap and see your month.'**
  String get featureDoseText;

  /// No description provided for @featureNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep notes for your doctor'**
  String get featureNotesTitle;

  /// No description provided for @featureNotesText.
  ///
  /// In en, this message translates to:
  /// **'Record symptoms, bleeding, diet changes and more.'**
  String get featureNotesText;

  /// No description provided for @disclaimerLong.
  ///
  /// In en, this message translates to:
  /// **'This app is for tracking only. It does not replace medical advice — always ask your doctor before changing your dose.'**
  String get disclaimerLong;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @medsOverline.
  ///
  /// In en, this message translates to:
  /// **'Your medicine and doses'**
  String get medsOverline;

  /// No description provided for @todaysDose.
  ///
  /// In en, this message translates to:
  /// **'Today\'s dose'**
  String get todaysDose;

  /// No description provided for @doseOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose options'**
  String get doseOptionsTitle;

  /// No description provided for @adherenceSemantics.
  ///
  /// In en, this message translates to:
  /// **'{percent} of this month\'s doses taken'**
  String adherenceSemantics(String percent);

  /// No description provided for @monthSoFar.
  ///
  /// In en, this message translates to:
  /// **'{month} so far'**
  String monthSoFar(String month);

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dayCount(int count);

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @sinceDate.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String sinceDate(String date);

  /// No description provided for @timeInRange3m.
  ///
  /// In en, this message translates to:
  /// **'In range · 3M'**
  String get timeInRange3m;

  /// No description provided for @daysSinceTest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day since test} other{days since test}}'**
  String daysSinceTest(int count);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @dosesTakenOf.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {total} taken'**
  String dosesTakenOf(int taken, int total);

  /// No description provided for @targetRangeLegend.
  ///
  /// In en, this message translates to:
  /// **'Target range'**
  String get targetRangeLegend;

  /// No description provided for @inrOverline.
  ///
  /// In en, this message translates to:
  /// **'Your trend'**
  String get inrOverline;

  /// No description provided for @inrTitle.
  ///
  /// In en, this message translates to:
  /// **'INR readings'**
  String get inrTitle;

  /// No description provided for @latestOn.
  ///
  /// In en, this message translates to:
  /// **'Latest · {date}'**
  String latestOn(String date);

  /// No description provided for @tapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get tapToEdit;

  /// No description provided for @hasNote.
  ///
  /// In en, this message translates to:
  /// **'Has a note'**
  String get hasNote;

  /// No description provided for @historyOverline.
  ///
  /// In en, this message translates to:
  /// **'Readings, doses and notes'**
  String get historyOverline;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @targetShort.
  ///
  /// In en, this message translates to:
  /// **'Target {min}–{max}'**
  String targetShort(String min, String max);

  /// No description provided for @inrNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get inrNoteLabel;

  /// No description provided for @inrNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Missed a dose, new medicine'**
  String get inrNoteHint;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @builtBy.
  ///
  /// In en, this message translates to:
  /// **'Built by {name}'**
  String builtBy(String name);

  /// No description provided for @languageSystemShort.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get languageSystemShort;

  /// No description provided for @themeSection.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeSection;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @otherDose.
  ///
  /// In en, this message translates to:
  /// **'Other dose'**
  String get otherDose;

  /// No description provided for @enterDoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter dose'**
  String get enterDoseTitle;

  /// No description provided for @doseMgLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose (mg)'**
  String get doseMgLabel;

  /// No description provided for @doseInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a dose from 0.25 to 20 mg, in steps of 0.25'**
  String get doseInvalid;

  /// No description provided for @addToDoseOptions.
  ///
  /// In en, this message translates to:
  /// **'Add to my dose options'**
  String get addToDoseOptions;

  /// No description provided for @useDose.
  ///
  /// In en, this message translates to:
  /// **'Use this dose'**
  String get useDose;

  /// No description provided for @editDoseOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your dose options'**
  String get editDoseOptionsTitle;

  /// No description provided for @doseOptionsHelp.
  ///
  /// In en, this message translates to:
  /// **'Add every dose your doctor has prescribed. They show as quick choices when you mark a dose.'**
  String get doseOptionsHelp;

  /// No description provided for @addDose.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addDose;

  /// No description provided for @removeDose.
  ///
  /// In en, this message translates to:
  /// **'Remove {dose}'**
  String removeDose(String dose);

  /// No description provided for @keepOneDose.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one dose.'**
  String get keepOneDose;

  /// No description provided for @doseOptionsSaved.
  ///
  /// In en, this message translates to:
  /// **'Dose options saved'**
  String get doseOptionsSaved;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Dose reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'A reminder at your daily dose time.'**
  String get reminderChannelDescription;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for your {medicine}'**
  String reminderTitle(String medicine);

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Take {dose} and tap Taken.'**
  String reminderBody(String dose);

  /// No description provided for @reminderBodyNoDose.
  ///
  /// In en, this message translates to:
  /// **'Open the app to mark your dose.'**
  String get reminderBodyNoDose;

  /// No description provided for @followUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you take your {medicine}?'**
  String followUpTitle(String medicine);

  /// No description provided for @followUpBody.
  ///
  /// In en, this message translates to:
  /// **'It was due at {time}.'**
  String followUpBody(String time);

  /// No description provided for @snoozeAction.
  ///
  /// In en, this message translates to:
  /// **'Snooze 15 min'**
  String get snoozeAction;

  /// No description provided for @remindersSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersSection;

  /// No description provided for @doseReminderSwitch.
  ///
  /// In en, this message translates to:
  /// **'Daily dose reminder'**
  String get doseReminderSwitch;

  /// No description provided for @doseReminderHelp.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String doseReminderHelp(String time);

  /// No description provided for @followUpSwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind again after 1 hour'**
  String get followUpSwitch;

  /// No description provided for @followUpHelp.
  ///
  /// In en, this message translates to:
  /// **'Only if the dose isn\'t marked yet'**
  String get followUpHelp;

  /// No description provided for @batteryHint.
  ///
  /// In en, this message translates to:
  /// **'If reminders don\'t arrive, set battery usage for INR Saathi to \"Unrestricted\" in phone settings.'**
  String get batteryHint;

  /// No description provided for @notificationsBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get notificationsBlockedTitle;

  /// No description provided for @notificationsBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so INR Saathi can remind you to take your dose.'**
  String get notificationsBlockedBody;

  /// No description provided for @exactAlarmsBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders may come late'**
  String get exactAlarmsBlockedTitle;

  /// No description provided for @exactAlarmsBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on \"Alarms & reminders\" for INR Saathi so reminders come on time.'**
  String get exactAlarmsBlockedBody;

  /// No description provided for @allowAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allowAction;

  /// No description provided for @entryLockedNotice.
  ///
  /// In en, this message translates to:
  /// **'Entries can be changed for 24 hours after saving. This one is locked to keep your history reliable.'**
  String get entryLockedNotice;

  /// No description provided for @editableUntil.
  ///
  /// In en, this message translates to:
  /// **'You can change this until {time}'**
  String editableUntil(String time);

  /// No description provided for @entryNowLocked.
  ///
  /// In en, this message translates to:
  /// **'This entry is now locked and can\'t be changed.'**
  String get entryNowLocked;

  /// No description provided for @viewInrTitle.
  ///
  /// In en, this message translates to:
  /// **'INR reading'**
  String get viewInrTitle;

  /// No description provided for @viewDoseTitle.
  ///
  /// In en, this message translates to:
  /// **'{medicine} dose'**
  String viewDoseTitle(String medicine);

  /// No description provided for @viewNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get viewNoteTitle;

  /// No description provided for @savedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved on'**
  String get savedOnLabel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;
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
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
