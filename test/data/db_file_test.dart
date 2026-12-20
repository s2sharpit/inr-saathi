import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inrsaathi/data/db_file.dart';

void main() {
  late Directory dir;
  File file(String name) => File('${dir.path}${Platform.pathSeparator}$name');

  setUp(() async => dir = await Directory.systemTemp.createTemp('db_file_'));
  tearDown(() => dir.delete(recursive: true));

  test('a new install uses the new name and creates nothing', () async {
    final db = await databaseFileIn(dir);
    expect(db.path, file('inrsaathi.sqlite').path);
    expect(await dir.list().isEmpty, isTrue);
  });

  test('the old file and its side files move to the new name', () async {
    await file('heartsafe.sqlite').writeAsString('data');
    await file('heartsafe.sqlite-wal').writeAsString('wal');
    await file('heartsafe.sqlite-shm').writeAsString('shm');

    final db = await databaseFileIn(dir);

    expect(await db.readAsString(), 'data');
    expect(await file('inrsaathi.sqlite-wal').readAsString(), 'wal');
    expect(await file('inrsaathi.sqlite-shm').readAsString(), 'shm');
    expect(await file('heartsafe.sqlite').exists(), isFalse);
    expect(await file('heartsafe.sqlite-wal').exists(), isFalse);
  });

  test('an existing new file is never overwritten', () async {
    await file('inrsaathi.sqlite').writeAsString('new');
    await file('heartsafe.sqlite').writeAsString('old');

    final db = await databaseFileIn(dir);

    expect(await db.readAsString(), 'new');
    expect(await file('heartsafe.sqlite').readAsString(), 'old');
  });

  test('a move stopped half way is finished on the next start', () async {
    // The side file already moved, the main file did not.
    await file('inrsaathi.sqlite-wal').writeAsString('wal');
    await file('heartsafe.sqlite').writeAsString('data');

    final db = await databaseFileIn(dir);

    expect(await db.readAsString(), 'data');
    expect(await file('inrsaathi.sqlite-wal').readAsString(), 'wal');
  });
}
