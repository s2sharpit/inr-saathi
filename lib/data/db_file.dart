import 'dart:io';

/// The database file name (without `.sqlite`).
const databaseName = 'inrsaathi';

/// The name used before the app was renamed from HeartSafe INR.
const legacyDatabaseName = 'heartsafe';

/// SQLite's side files that belong to a database file.
const _sideSuffixes = ['-wal', '-shm', '-journal'];

/// Returns the database file in [directory], first renaming the file from
/// the app's old name if only that one exists, so existing users keep their
/// data. The side files move before the main file: if the app stops half
/// way, the old main file is still there and the next start finishes the
/// move.
Future<File> databaseFileIn(Directory directory) async {
  File file(String name) =>
      File('${directory.path}${Platform.pathSeparator}$name');

  final current = file('$databaseName.sqlite');
  final legacy = file('$legacyDatabaseName.sqlite');
  if (!await current.exists() && await legacy.exists()) {
    for (final suffix in _sideSuffixes) {
      final side = file('$legacyDatabaseName.sqlite$suffix');
      if (await side.exists()) {
        await side.rename('${current.path}$suffix');
      }
    }
    await legacy.rename(current.path);
  }
  return current;
}
