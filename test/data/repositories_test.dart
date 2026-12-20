import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heartsafe_inr/data/database.dart';
import 'package:heartsafe_inr/data/repositories.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late ProfileRepository profile;
  late InrRepository inr;
  late MedicationRepository meds;
  late NoteRepository notes;
  late SettingsRepository settings;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    profile = ProfileRepository(db);
    inr = InrRepository(db);
    meds = MedicationRepository(db);
    notes = NoteRepository(db);
    settings = SettingsRepository(db);
  });

  tearDown(() => db.close());

  Future<void> saveProfile({String medicine = 'Warfarin', double min = 2.0}) =>
      profile.save(
        name: 'Asha',
        phone: '9876543210',
        doctorName: 'Dr. Rao',
        medicineName: medicine,
        medicineTime: '18:00',
        inrMin: min,
        inrMax: 3.0,
      );

  test('no profile until saved, then it is complete', () async {
    expect(await profile.get(), isNull);
    expect(ProfileRepository.isComplete(null), isFalse);

    await saveProfile();
    final p = await profile.get();
    expect(p!.name, 'Asha');
    expect(p.inrMin, 2.0);
    expect(ProfileRepository.isComplete(p), isTrue);
  });

  test('saving again updates the single profile row', () async {
    await saveProfile();
    await saveProfile(min: 2.5);
    final rows = await db.select(db.userProfiles).get();
    expect(rows, hasLength(1));
    expect(rows.single.inrMin, 2.5);
  });

  test('profile medicine is added to the checklist once', () async {
    await saveProfile(medicine: 'Warfarin');
    await saveProfile(medicine: 'warfarin');
    final list = await meds.list();
    expect(list.map((m) => m.name), ['Warfarin']);
    expect(MedicationRepository.dosagesOf(list.single), [3, 3.5, 4, 5]);
  });

  test('dose options can be added, replaced and stay sorted', () async {
    await saveProfile();
    var m = (await meds.list()).single;
    await meds.addDosage(m, 7.5);
    m = (await meds.list()).single;
    await meds.addDosage(m, 1.25);
    m = (await meds.list()).single;
    expect(MedicationRepository.dosagesOf(m), [1.25, 3, 3.5, 4, 5, 7.5]);

    await meds.addDosage(m, 4);
    m = (await meds.list()).single;
    expect(MedicationRepository.dosagesOf(m), hasLength(6));

    await meds.setDosages(m.id, [5, 2.5, 5]);
    m = (await meds.list()).single;
    expect(m.dosages, '2.5,5');
  });

  test('INR logs come back newest first', () async {
    await inr.add(2.1, measuredAt: DateTime(2026, 1, 1));
    await inr.add(3.4, measuredAt: DateTime(2026, 2, 1));
    final logs = await inr.list();
    expect(logs.map((l) => l.value), [3.4, 2.1]);
  });

  test('medication intake shows in today and in logs with its name', () async {
    await saveProfile();
    final med = (await meds.list()).single;
    expect(await meds.takenToday(), isEmpty);

    await meds.logIntake(medicationId: med.id, dosage: 3.5, taken: true);
    expect(await meds.takenToday(), {med.id});

    final logs = await meds.listLogs();
    expect(logs.single.medicationName, 'Warfarin');
    expect(logs.single.log.dosage, 3.5);
  });

  test('profile stream reports changes and reset clears everything', () async {
    final events = <UserProfile?>[];
    final sub = profile.watch().listen(events.add);

    await saveProfile();
    await notes.add(title: 'fever');
    await inr.add(2.5);
    await pumpEventQueue();
    expect(events.last, isNotNull);

    await db.wipe();
    await pumpEventQueue();
    expect(events.last, isNull);
    expect(await notes.list(), isEmpty);
    expect(await inr.list(), isEmpty);
    expect(await meds.list(), isEmpty);
    await sub.cancel();
  });

  test('INR readings can be edited and deleted', () async {
    final id = await inr.add(2.1, measuredAt: DateTime(2026, 1, 1));
    await inr.update(
      id,
      value: 2.8,
      measuredAt: DateTime(2026, 1, 2),
      notes: 'New brand',
    );
    final edited = (await inr.list()).single;
    expect(edited.value, 2.8);
    expect(edited.measuredAt, DateTime(2026, 1, 2));
    expect(edited.notes, 'New brand');
    await inr.delete(id);
    expect(await inr.list(), isEmpty);
  });

  test(
    'undo removes a dose from today, and lastDose remembers the usual dose',
    () async {
      await saveProfile();
      final med = (await meds.list()).single;
      expect(await meds.lastDose(med.id), isNull);

      await meds.logIntake(
        medicationId: med.id,
        dosage: 3.5,
        taken: true,
        intakeDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      final id = await meds.logIntake(
        medicationId: med.id,
        dosage: 3.5,
        taken: true,
      );
      expect(await meds.takenToday(), {med.id});
      expect(await meds.lastDose(med.id), 3.5);

      await meds.deleteLog(id); // Undo
      expect(await meds.takenToday(), isEmpty);
      expect((await meds.listLogs()).length, 1);

      final remaining = (await meds.listLogs()).single;
      await meds.updateLog(
        remaining.log.id,
        dosage: 4,
        intakeDate: remaining.log.intakeDate,
      );
      expect(await meds.lastDose(med.id), 4);
      expect((await meds.listLogs()).single.medicationName, 'Warfarin');
    },
  );

  test('notes can be edited and deleted', () async {
    await notes.add(title: 'Nosebleed');
    final n = (await notes.list()).single;
    await notes.update(n.id, title: 'Small nosebleed', content: '5 min');
    expect((await notes.list()).single.title, 'Small nosebleed');
    await notes.delete(n.id);
    expect(await notes.list(), isEmpty);
  });

  test('settings store, overwrite and remove values', () async {
    expect(await settings.get(SettingsRepository.locale), isNull);
    await settings.set(SettingsRepository.locale, 'hi');
    await settings.set(SettingsRepository.locale, 'en');
    expect(await settings.get(SettingsRepository.locale), 'en');
    await settings.remove(SettingsRepository.locale);
    expect(await settings.get(SettingsRepository.locale), isNull);
  });

  test('entries lock 24 hours after they are saved', () async {
    final old = DateTime.now().subtract(const Duration(hours: 25));
    final locked = throwsA(isA<EntryLockedException>());

    // INR reading: editable while fresh, locked once backdated.
    final r = await inr.add(2.5);
    await inr.update(r, value: 2.6, measuredAt: DateTime.now(), notes: null);
    await (db.update(db.inrLogs)..where((l) => l.id.equals(r))).write(
      InrLogsCompanion(createdAt: Value(old)),
    );
    await expectLater(
      inr.update(r, value: 2.7, measuredAt: DateTime.now(), notes: null),
      locked,
    );
    await expectLater(inr.delete(r), locked);
    expect((await inr.list()).single.value, 2.6);

    // Dose log.
    await saveProfile();
    final med = (await meds.list()).single;
    final d = await meds.logIntake(
      medicationId: med.id,
      dosage: 5,
      taken: true,
    );
    await meds.updateLog(d, dosage: 4, intakeDate: DateTime.now());
    await (db.update(db.medicationLogs)..where((l) => l.id.equals(d))).write(
      MedicationLogsCompanion(createdAt: Value(old)),
    );
    await expectLater(
      meds.updateLog(d, dosage: 3, intakeDate: DateTime.now()),
      locked,
    );
    await expectLater(meds.deleteLog(d), locked);
    expect((await meds.listLogs()).single.log.dosage, 4);

    // Note.
    await notes.add(title: 'Clinic');
    final n = (await notes.list()).single.id;
    await notes.update(n, title: 'Clinic visit', content: '');
    await (db.update(db.healthNotes)..where((x) => x.id.equals(n))).write(
      HealthNotesCompanion(createdAt: Value(old)),
    );
    await expectLater(notes.update(n, title: 'X', content: ''), locked);
    await expectLater(notes.delete(n), locked);
    expect((await notes.list()).single.title, 'Clinic visit');
  });
}
