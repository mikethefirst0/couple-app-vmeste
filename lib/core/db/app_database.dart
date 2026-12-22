import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// System columns shared by every synchronisable entity (BLUEPRINT §3).
mixin SyncEntityColumns on Table {
  TextColumn get id => text()();

  TextColumn get authorId => text()();

  DateTimeColumn get updatedAtUtc => dateTime()();

  DateTimeColumn get deletedAtUtc => dateTime().nullable()();

  TextColumn get visibility => text().withDefault(const Constant('shared'))();

  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class GratitudeEntries extends Table with SyncEntityColumns {
  TextColumn get body => text()();

  TextColumn get partnerReaction => text().nullable()();

  DateTimeColumn get createdAtUtc => dateTime()();
}

class LoveMapAnswers extends Table with SyncEntityColumns {
  TextColumn get questionId => text()();

  TextColumn get answer => text()();

  DateTimeColumn get createdAtUtc => dateTime()();
}

class BatteryLogs extends Table with SyncEntityColumns {
  IntColumn get level => integer()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get loggedAtUtc => dateTime()();
}

class ImportantDates extends Table with SyncEntityColumns {
  TextColumn get title => text()();

  DateTimeColumn get dateUtc => dateTime()();

  IntColumn get reminderDaysBefore =>
      integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAtUtc => dateTime()();
}

@DriftDatabase(
  tables: [GratitudeEntries, LoveMapAnswers, BatteryLogs, ImportantDates],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'couple_app',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
