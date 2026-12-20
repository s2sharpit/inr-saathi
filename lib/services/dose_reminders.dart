import 'dart:async';
import 'dart:ui' show DartPluginRegistrant, PlatformDispatcher;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/database.dart';
import '../data/db_file.dart';
import '../data/repositories.dart';
import '../l10n/app_localizations.dart';
import '../logic/reminder_plan.dart';
import '../utils/format.dart';

/// Opens the app's database. Shared across isolates so a dose marked from a
/// notification (in a background isolate) shows up at once in the open app.
/// The file lives in the app's documents folder, as drift_flutter's default;
/// one from before the rename is moved to the new name first.
QueryExecutor openAppDatabase() => driftDatabase(
  name: databaseName,
  native: DriftNativeOptions(
    shareAcrossIsolates: true,
    databasePath: () async =>
        (await databaseFileIn(await getApplicationDocumentsDirectory())).path,
  ),
);

/// What may stop reminders from arriving (Android).
enum ReminderBlock {
  /// Nothing; reminders can be shown on time.
  none,

  /// Notifications are turned off for the app.
  notifications,

  /// "Alarms & reminders" is off, so reminders may come late.
  exactAlarms,
}

const _channelId = 'dose_reminders';
const _actionTaken = 'taken';
const _actionSnooze = 'snooze';
const _snoozeFor = Duration(minutes: 15);

/// Daily dose reminders (PRD FR-6): a notification at the dose time with
/// "Taken" and "Snooze 15 min", and a follow-up an hour later. Reminders
/// are rescheduled whenever the profile, today's doses or the reminder
/// settings change (see [start]).
class DoseReminders {
  DoseReminders._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
    );
    _ready = true;
  }

  static StreamSubscription<void>? _watch;
  static Timer? _debounce;

  /// Keeps reminders in step with the app's data. Call once after
  /// `AppData.init`.
  static Future<void> start(AppData data) async {
    if (!_supported || _watch != null) return;
    try {
      await _init();
    } catch (e) {
      debugPrint('Reminders unavailable: $e');
      return;
    }
    final changes = StreamGroupLite.merge<void>([
      data.profile.watch(),
      data.medications.watchTakenToday(),
      data.settings.watch(SettingsRepository.remindersEnabled),
      data.settings.watch(SettingsRepository.reminderFollowUp),
      data.settings.watch(SettingsRepository.locale),
    ]);
    _watch = changes.listen((_) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        sync(data).catchError((Object e) => debugPrint('Reminders: $e'));
      });
    });
  }

  /// Schedules the coming reminders from scratch (call when the app comes
  /// back to the foreground, as "today" may have changed).
  static Future<void> sync(AppData data) async {
    if (!_supported) return;
    await _init();
    await _schedule(
      profile: data.profile,
      meds: data.medications,
      settings: data.settings,
    );
  }

  static Future<void> _schedule({
    required ProfileRepository profile,
    required MedicationRepository meds,
    required SettingsRepository settings,
  }) async {
    final p = await profile.get();
    final enabled =
        await settings.get(SettingsRepository.remindersEnabled) != '0';
    final followUp =
        await settings.get(SettingsRepository.reminderFollowUp) != '0';
    final med = p == null ? null : await _medicationFor(meds, p);

    // Drop what was scheduled before (keeping a pending snooze).
    for (final r in await _plugin.pendingNotificationRequests()) {
      if (r.id != snoozeNotificationId) await _plugin.cancel(id: r.id);
    }
    if (!enabled || p == null || med == null || p.medicineTime.isEmpty) {
      await _plugin.cancel(id: snoozeNotificationId);
      return;
    }

    final now = DateTime.now();
    final takenToday = (await meds.takenToday()).contains(med.id);
    if (takenToday) {
      // Clear today's notifications that are still showing.
      await _plugin.cancel(id: snoozeNotificationId);
      await _plugin.cancel(id: reminderId(now, ReminderKind.dose));
      await _plugin.cancel(id: reminderId(now, ReminderKind.followUp));
    }
    final plan = planReminders(
      hhmm: p.medicineTime,
      now: now,
      takenToday: takenToday,
      followUp: followUp,
    );
    if (plan.isEmpty) return;

    final l = await _strings(settings);
    final dose = await _usualDose(meds, med);
    final mode = await _scheduleMode();
    final time = fmtClock(p.medicineTime);
    for (final r in plan) {
      final text = _text(l, r.kind, med.name, time, dose);
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        title: text.title,
        body: text.body,
        payload: med.id,
        notificationDetails: _details(l, dose),
        androidScheduleMode: mode,
      );
    }
  }

  static ({String title, String body}) _text(
    AppLocalizations l,
    ReminderKind kind,
    String medicine,
    String time,
    double? dose,
  ) => switch (kind) {
    ReminderKind.dose => (
      title: l.reminderTitle(medicine),
      body: dose == null ? l.reminderBodyNoDose : l.reminderBody(fmtDose(dose)),
    ),
    ReminderKind.followUp => (
      title: l.followUpTitle(medicine),
      body: l.followUpBody(time),
    ),
  };

  static NotificationDetails _details(AppLocalizations l, double? dose) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l.reminderChannelName,
          channelDescription: l.reminderChannelDescription,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          actions: [
            // Without a usual dose, tapping the notification opens the app
            // to pick one.
            if (dose != null)
              AndroidNotificationAction(
                _actionTaken,
                l.takenButton(fmtDose(dose)),
              ),
            AndroidNotificationAction(_actionSnooze, l.snoozeAction),
          ],
        ),
      );

  /// Exact timing when "Alarms & reminders" is allowed, otherwise Android
  /// may deliver the reminder a few minutes late.
  static Future<AndroidScheduleMode> _scheduleMode() async {
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// The profile's medicine (reminders cover the daily anticoagulant).
  static Future<Medication?> _medicationFor(
    MedicationRepository meds,
    UserProfile p,
  ) async {
    final name = p.medicineName.trim().toLowerCase();
    if (name.isEmpty) return null;
    for (final m in await meds.list()) {
      if (m.name.trim().toLowerCase() == name) return m;
    }
    return null;
  }

  /// The dose "Taken" logs: the last one taken, or the only option.
  static Future<double?> _usualDose(
    MedicationRepository meds,
    Medication med,
  ) async {
    final last = await meds.lastDose(med.id);
    if (last != null) return last;
    final options = MedicationRepository.dosagesOf(med);
    return options.length == 1 ? options.single : null;
  }

  static Future<AppLocalizations> _strings(SettingsRepository settings) async {
    final code =
        await settings.get(SettingsRepository.locale) ??
        PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == code,
    );
    return lookupAppLocalizations(Locale(supported ? code : 'en'));
  }

  // ---- Permissions ----

  /// What, if anything, keeps reminders from arriving on time.
  static Future<ReminderBlock> block() async {
    if (!_supported) return ReminderBlock.none;
    await _init();
    final android = _android;
    if (android == null) return ReminderBlock.none;
    if (await android.areNotificationsEnabled() == false) {
      return ReminderBlock.notifications;
    }
    if (await android.canScheduleExactNotifications() == false) {
      return ReminderBlock.exactAlarms;
    }
    return ReminderBlock.none;
  }

  /// Asks for the notification permission (Android 13+). Returns whether
  /// notifications are allowed afterwards.
  static Future<bool> requestNotifications() async {
    if (!_supported) return true;
    await _init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  /// Opens the "Alarms & reminders" setting for the app (Android 12+).
  static Future<void> requestExactAlarms() async {
    if (!_supported) return;
    await _init();
    await _android?.requestExactAlarmsPermission();
  }

  /// Opens the app's notification settings (when the permission can no
  /// longer be asked for).
  static Future<void> openNotificationSettings() async {
    if (!_supported) return;
    await _init();
    await _plugin.openAppNotificationSettings();
  }

  // ---- Notification buttons ----

  static void _onResponse(NotificationResponse r) {
    // The app is open: use its database connection.
    unawaited(
      _handle(
        r,
        AppData.instance,
      ).catchError((Object e) => debugPrint('Reminder action failed: $e')),
    );
  }

  static Future<void> _handle(NotificationResponse r, AppData data) async {
    final medId = r.payload;
    switch (r.actionId) {
      case _actionTaken when medId != null:
        await _markTaken(data.medications, medId);
        await _schedule(
          profile: data.profile,
          meds: data.medications,
          settings: data.settings,
        );
      case _actionSnooze:
        await _snooze(r, data);
      default:
        // Tapping the notification just opens the app.
        break;
    }
  }

  static Future<void> _markTaken(MedicationRepository meds, String id) async {
    if ((await meds.takenToday()).contains(id)) return;
    final med = (await meds.list()).where((m) => m.id == id).firstOrNull;
    if (med == null) return;
    final dose = await _usualDose(meds, med);
    if (dose == null) return;
    await meds.logIntake(medicationId: id, dosage: dose, taken: true);
  }

  /// Shows the dose reminder again in 15 minutes. (Android has already
  /// removed the notification, so its text is built again.)
  static Future<void> _snooze(NotificationResponse r, AppData data) async {
    final p = await data.profile.get();
    final med = p == null ? null : await _medicationFor(data.medications, p);
    if (p == null || med == null) return;
    final l = await _strings(data.settings);
    final dose = await _usualDose(data.medications, med);
    final text = _text(
      l,
      ReminderKind.dose,
      med.name,
      fmtClock(p.medicineTime),
      dose,
    );
    await _plugin.zonedSchedule(
      id: snoozeNotificationId,
      scheduledDate: tz.TZDateTime.from(DateTime.now().add(_snoozeFor), tz.UTC),
      title: text.title,
      body: text.body,
      payload: med.id,
      notificationDetails: _details(l, dose),
      androidScheduleMode: await _scheduleMode(),
    );
  }
}

/// Runs in a background isolate whenever a notification button ("Taken",
/// "Snooze") is pressed, whether or not the app is open. The database is
/// shared with the app's isolate, so an open Today screen updates at once.
@pragma('vm:entry-point')
Future<void> onBackgroundResponse(NotificationResponse r) async {
  DartPluginRegistrant.ensureInitialized();
  AppData.init(AppDatabase(openAppDatabase()));
  try {
    await DoseReminders._handle(r, AppData.instance);
  } catch (e) {
    debugPrint('Reminder action failed: $e');
  }
}

/// Merges streams without another dependency.
class StreamGroupLite {
  static Stream<T> merge<T>(List<Stream<Object?>> streams) {
    late StreamController<T> controller;
    final subs = <StreamSubscription<Object?>>[];
    controller = StreamController<T>(
      onListen: () {
        for (final s in streams) {
          subs.add(
            s.listen(
              (_) => controller.add(null as T),
              onError: controller.addError,
            ),
          );
        }
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }
}
