import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../logic/edit_lock.dart';
import 'database.dart';

export 'database.dart'
    show UserProfile, InrLog, Medication, MedicationLog, HealthNote, Reminder;

String _newId() => const Uuid().v4();

/// Thrown when changing an entry saved more than [editWindow] ago.
class EntryLockedException implements Exception {
  const EntryLockedException();

  @override
  String toString() => 'EntryLockedException';
}

/// Throws [EntryLockedException] if row [id] of [table] can no longer be
/// changed. A missing row is left to the update (which then does nothing).
Future<void> _checkEditable<T extends SyncColumns, D>(
  AppDatabase db,
  TableInfo<T, D> table,
  String id,
) async {
  final t = table.asDslTable;
  final row =
      await (db.selectOnly(table)
            ..addColumns([t.createdAt])
            ..where(t.id.equals(id)))
          .getSingleOrNull();
  final createdAt = row?.read(t.createdAt);
  if (createdAt != null && isLocked(createdAt, DateTime.now())) {
    throw const EntryLockedException();
  }
}

/// Entry point to the app's data. Screens talk to these repositories, never to
/// the database directly, so a sync layer can be added later without UI changes.
class AppData {
  AppData._(this.db)
    : profile = ProfileRepository(db),
      inr = InrRepository(db),
      medications = MedicationRepository(db),
      notes = NoteRepository(db),
      settings = SettingsRepository(db);

  static AppData? _instance;

  /// The shared instance. Call [init] once in `main()` before using it.
  static AppData get instance =>
      _instance ?? (throw StateError('AppData.init() was not called'));

  static void init(AppDatabase db) {
    _instance ??= AppData._(db);
  }

  final AppDatabase db;
  final ProfileRepository profile;
  final InrRepository inr;
  final MedicationRepository medications;
  final NoteRepository notes;
  final SettingsRepository settings;

  /// Erases all local data. The app returns to the welcome screen.
  Future<void> resetAll() => db.wipe();
}

class ProfileRepository {
  ProfileRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$UserProfilesTable, UserProfile> _query() =>
      _db.select(_db.userProfiles)
        ..where((p) => p.deletedAt.isNull())
        ..limit(1);

  Future<UserProfile?> get() => _query().getSingleOrNull();

  /// Emits the profile now and whenever it changes (null when none exists).
  Stream<UserProfile?> watch() => _query().watchSingleOrNull();

  static bool isComplete(UserProfile? p) =>
      p != null &&
      p.name.trim().isNotEmpty &&
      p.phone.trim().isNotEmpty &&
      p.doctorName.trim().isNotEmpty &&
      p.medicineName.trim().isNotEmpty &&
      p.medicineTime.trim().isNotEmpty;

  /// Creates the profile or updates the existing one. Also makes sure the
  /// profile's medicine appears in the medication checklist.
  Future<void> save({
    required String name,
    required String phone,
    required String doctorName,
    required String medicineName,
    required String medicineTime,
    required double inrMin,
    required double inrMax,
  }) {
    return _db.transaction(() async {
      final now = DateTime.now();
      final existing = await get();
      final companion = UserProfilesCompanion(
        name: Value(name),
        phone: Value(phone),
        doctorName: Value(doctorName),
        medicineName: Value(medicineName),
        medicineTime: Value(medicineTime),
        inrMin: Value(inrMin),
        inrMax: Value(inrMax),
        updatedAt: Value(now),
      );
      if (existing == null) {
        await _db.into(_db.userProfiles).insert(companion);
      } else {
        await (_db.update(
          _db.userProfiles,
        )..where((p) => p.id.equals(existing.id))).write(companion);
      }
      await MedicationRepository(_db).ensureExists(medicineName);
    });
  }
}

class InrRepository {
  InrRepository(this._db);
  final AppDatabase _db;

  /// Returns the new reading's id.
  Future<String> add(
    double value, {
    DateTime? measuredAt,
    String? notes,
  }) async {
    final id = _newId();
    await _db
        .into(_db.inrLogs)
        .insert(
          InrLogsCompanion.insert(
            id: Value(id),
            value: value,
            measuredAt: Value.absentIfNull(measuredAt),
            notes: Value(notes),
          ),
        );
    return id;
  }

  Future<void> update(
    String id, {
    required double value,
    required DateTime measuredAt,
    required String? notes,
  }) async {
    await _checkEditable(_db, _db.inrLogs, id);
    await (_db.update(_db.inrLogs)..where((l) => l.id.equals(id))).write(
      InrLogsCompanion(
        value: Value(value),
        measuredAt: Value(measuredAt),
        notes: Value(notes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Soft delete, so the deletion can be synced later.
  Future<void> delete(String id) async {
    await _checkEditable(_db, _db.inrLogs, id);
    await (_db.update(_db.inrLogs)..where((l) => l.id.equals(id))).write(
      InrLogsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  SimpleSelectStatement<$InrLogsTable, InrLog> _all() => _db.select(_db.inrLogs)
    ..where((l) => l.deletedAt.isNull())
    ..orderBy([(l) => OrderingTerm.desc(l.measuredAt)]);

  /// Newest first.
  Future<List<InrLog>> list() => _all().get();

  /// Newest first; emits again whenever readings change.
  Stream<List<InrLog>> watch() => _all().watch();
}

/// A medication log together with its medication, for display and editing.
class MedicationLogEntry {
  MedicationLogEntry(this.log, this.medication);
  final MedicationLog log;
  final Medication medication;
  String get medicationName => medication.name;
}

class MedicationRepository {
  MedicationRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$MedicationsTable, Medication> _all() =>
      _db.select(_db.medications)
        ..where((m) => m.deletedAt.isNull())
        ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]);

  Future<List<Medication>> list() => _all().get();

  Stream<List<Medication>> watch() => _all().watch();

  /// Adds a medication with this name unless one already exists.
  Future<void> ensureExists(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final match =
        await (_db.select(_db.medications)
              ..where(
                (m) =>
                    m.deletedAt.isNull() &
                    m.name.lower().equals(trimmed.toLowerCase()),
              )
              ..limit(1))
            .getSingleOrNull();
    if (match == null) {
      await _db
          .into(_db.medications)
          .insert(MedicationsCompanion.insert(name: trimmed));
    }
  }

  static List<double> dosagesOf(Medication m) => m.dosages
      .split(',')
      .map((s) => double.tryParse(s.trim()))
      .whereType<double>()
      .toList();

  /// Replaces a medication's dose options (sorted, duplicates dropped).
  Future<void> setDosages(String medicationId, Iterable<double> doses) {
    final sorted = doses.toSet().toList()..sort();
    return (_db.update(
      _db.medications,
    )..where((m) => m.id.equals(medicationId))).write(
      MedicationsCompanion(
        dosages: Value(sorted.map(_fmtMg).join(',')),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Adds one dose to a medication's options; no-op if already there.
  Future<void> addDosage(Medication m, double mg) async {
    final doses = dosagesOf(m);
    if (doses.contains(mg)) return;
    await setDosages(m.id, [...doses, mg]);
  }

  static String _fmtMg(double mg) =>
      mg == mg.roundToDouble() ? mg.toStringAsFixed(0) : mg.toString();

  /// Records a dose and returns the log's id (used for "Undo").
  Future<String> logIntake({
    required String medicationId,
    required double dosage,
    required bool taken,
    DateTime? intakeDate,
  }) async {
    final id = _newId();
    await _db
        .into(_db.medicationLogs)
        .insert(
          MedicationLogsCompanion.insert(
            id: Value(id),
            medicationId: medicationId,
            dosage: dosage,
            intakeDate: intakeDate ?? DateTime.now(),
            taken: taken,
          ),
        );
    return id;
  }

  Future<void> updateLog(
    String id, {
    required double dosage,
    required DateTime intakeDate,
  }) async {
    await _checkEditable(_db, _db.medicationLogs, id);
    await (_db.update(_db.medicationLogs)..where((l) => l.id.equals(id))).write(
      MedicationLogsCompanion(
        dosage: Value(dosage),
        intakeDate: Value(intakeDate),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Soft delete, so the deletion can be synced later.
  Future<void> deleteLog(String id) async {
    await _checkEditable(_db, _db.medicationLogs, id);
    await (_db.update(_db.medicationLogs)..where((l) => l.id.equals(id))).write(
      MedicationLogsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// The dose most recently marked as taken for this medication, if any.
  Future<double?> lastDose(String medicationId) async {
    final log =
        await (_db.select(_db.medicationLogs)
              ..where(
                (l) =>
                    l.deletedAt.isNull() &
                    l.taken.equals(true) &
                    l.medicationId.equals(medicationId),
              )
              ..orderBy([(l) => OrderingTerm.desc(l.intakeDate)])
              ..limit(1))
            .getSingleOrNull();
    return log?.dosage;
  }

  SimpleSelectStatement<$MedicationLogsTable, MedicationLog> _takenToday() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return _db.select(_db.medicationLogs)..where(
      (l) =>
          l.deletedAt.isNull() &
          l.taken.equals(true) &
          l.intakeDate.isBetweenValues(start, end),
    );
  }

  /// IDs of medications marked as taken today.
  Future<Set<String>> takenToday() async =>
      (await _takenToday().get()).map((l) => l.medicationId).toSet();

  /// Doses marked as taken today; emits again whenever logs change.
  Stream<List<MedicationLog>> watchTakenToday() => _takenToday().watch();

  JoinedSelectStatement<HasResultSet, dynamic> _logsQuery() =>
      _db.select(_db.medicationLogs).join([
          innerJoin(
            _db.medications,
            _db.medications.id.equalsExp(_db.medicationLogs.medicationId),
          ),
        ])
        ..where(_db.medicationLogs.deletedAt.isNull())
        ..orderBy([OrderingTerm.desc(_db.medicationLogs.intakeDate)]);

  List<MedicationLogEntry> _toEntries(List<TypedResult> rows) => rows
      .map(
        (r) => MedicationLogEntry(
          r.readTable(_db.medicationLogs),
          r.readTable(_db.medications),
        ),
      )
      .toList();

  /// Newest first.
  Future<List<MedicationLogEntry>> listLogs() async =>
      _toEntries(await _logsQuery().get());

  /// Newest first; emits again whenever logs change.
  Stream<List<MedicationLogEntry>> watchLogs() =>
      _logsQuery().watch().map(_toEntries);
}

class NoteRepository {
  NoteRepository(this._db);
  final AppDatabase _db;

  Future<void> add({required String title, String content = ''}) {
    return _db
        .into(_db.healthNotes)
        .insert(
          HealthNotesCompanion.insert(title: title, content: Value(content)),
        );
  }

  Future<void> update(
    String id, {
    required String title,
    required String content,
  }) async {
    await _checkEditable(_db, _db.healthNotes, id);
    await (_db.update(_db.healthNotes)..where((n) => n.id.equals(id))).write(
      HealthNotesCompanion(
        title: Value(title),
        content: Value(content),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Soft delete, so the deletion can be synced later.
  Future<void> delete(String id) async {
    await _checkEditable(_db, _db.healthNotes, id);
    await (_db.update(_db.healthNotes)..where((n) => n.id.equals(id))).write(
      HealthNotesCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  SimpleSelectStatement<$HealthNotesTable, HealthNote> _all() =>
      _db.select(_db.healthNotes)
        ..where((n) => n.deletedAt.isNull())
        ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]);

  /// Newest first.
  Future<List<HealthNote>> list() => _all().get();

  /// Newest first; emits again whenever notes change.
  Stream<List<HealthNote>> watch() => _all().watch();
}

/// Device preferences such as language and dismissed cards.
class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  static const locale = 'locale';

  /// 'light' or 'dark'; absent to follow the phone.
  static const themeMode = 'theme_mode';
  static const onboardingDismissed = 'onboarding_dismissed';
  static const backupNudgeSnoozedUntil = 'backup_nudge_snoozed_until';

  /// Dose reminders; on unless set to '0'.
  static const remindersEnabled = 'reminders_enabled';

  /// Second reminder an hour after the dose time; on unless set to '0'.
  static const reminderFollowUp = 'reminder_follow_up';

  /// Set once the notification permission has been asked for.
  static const notificationPermissionAsked = 'notification_permission_asked';

  SingleOrNullSelectable<AppSetting> _row(String key) =>
      _db.select(_db.appSettings)..where((s) => s.key.equals(key));

  Future<String?> get(String key) async =>
      (await _row(key).getSingleOrNull())?.value;

  Stream<String?> watch(String key) =>
      _row(key).watchSingleOrNull().map((r) => r?.value);

  Future<void> set(String key, String value) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: key, value: value),
      );

  Future<void> remove(String key) =>
      (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
}
