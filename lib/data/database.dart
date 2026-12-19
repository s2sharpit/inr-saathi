import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

part 'database.g.dart';

const _uuid = Uuid();

/// Columns every table shares, so records can be synced to a server later:
/// client-generated UUIDs, timestamps for last-write-wins, soft deletes.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(() => _uuid.v4())();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The single local user's profile.
class UserProfiles extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get doctorName => text().withDefault(const Constant(''))();
  TextColumn get medicineName => text().withDefault(const Constant(''))();

  /// Daily dose time as "HH:mm".
  TextColumn get medicineTime => text().withDefault(const Constant(''))();
  RealColumn get inrMin => real().withDefault(const Constant(2.0))();
  RealColumn get inrMax => real().withDefault(const Constant(3.0))();
}

class InrLogs extends Table with SyncColumns {
  RealColumn get value => real()();
  DateTimeColumn get measuredAt => dateTime().clientDefault(DateTime.now)();
  TextColumn get notes => text().nullable()();
}

class Medications extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();

  /// Selectable doses in mg, stored as a comma-separated list, e.g. "3,3.5,4,5".
  TextColumn get dosages => text().withDefault(const Constant('3,3.5,4,5'))();
}

class MedicationLogs extends Table with SyncColumns {
  TextColumn get medicationId => text().references(Medications, #id)();
  RealColumn get dosage => real()();
  DateTimeColumn get intakeDate => dateTime()();
  BoolColumn get taken => boolean()();
}

class Reminders extends Table with SyncColumns {
  TextColumn get type => text()();
  TextColumn get medicationId =>
      text().nullable().references(Medications, #id)();
  DateTimeColumn get reminderTime => dateTime()();
  TextColumn get repeatPattern => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

class HealthNotes extends Table with SyncColumns {
  TextColumn get title => text()();
  TextColumn get content => text().withDefault(const Constant(''))();
}

/// Small key-value store for app preferences (language, dismissed cards).
/// Device-only: never synced.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    UserProfiles,
    InrLogs,
    Medications,
    MedicationLogs,
    Reminders,
    HealthNotes,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// In the app, pass `driftDatabase(name: 'heartsafe')` (see main.dart);
  /// in tests, an in-memory `NativeDatabase.memory()`.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(appSettings);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Deletes every row in every table (used by "Reset app data").
  Future<void> wipe() => transaction(() async {
    for (final table in allTables.toList().reversed) {
      await delete(table).go();
    }
  });
}
