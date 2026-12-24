import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// System columns shared by every Wave 1 synchronisable entity (BLUEPRINT §3).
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

/// Shared system columns for Wave 2 synchronisable entities
/// (BLUEPRINT_WAVE2 §2): `id`, `createdAtUtc`, `updatedAtUtc`,
/// `deletedAtUtc` (tombstone), `authorDeviceId` and `isPrivate`.
mixin Wave2SyncColumns on Table {
  TextColumn get id => text()();

  DateTimeColumn get createdAtUtc => dateTime()();

  DateTimeColumn get updatedAtUtc => dateTime()();

  DateTimeColumn get deletedAtUtc => dateTime().nullable()();

  TextColumn get authorDeviceId => text()();

  BoolColumn get isPrivate => boolean().withDefault(const Constant(false))();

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

class CheckIns extends Table with Wave2SyncColumns {
  /// Local calendar day formatted as `yyyy-MM-dd`.
  TextColumn get day => text()();

  IntColumn get moodScore => integer()();

  IntColumn get energyScore => integer()();

  TextColumn get note => text().nullable()();

  /// Mood and note become visible to the partner only after sharing.
  DateTimeColumn get sharedAtUtc => dateTime().nullable()();
}

class NvcDrafts extends Table with Wave2SyncColumns {
  TextColumn get observation => text().withDefault(const Constant(''))();

  TextColumn get feeling => text().withDefault(const Constant(''))();

  TextColumn get need => text().withDefault(const Constant(''))();

  TextColumn get request => text().withDefault(const Constant(''))();

  IntColumn get step => integer().withDefault(const Constant(0))();

  /// Drafts stay private until explicitly sent to the partner.
  DateTimeColumn get sentAtUtc => dateTime().nullable()();

  @override
  BoolColumn get isPrivate => boolean().withDefault(const Constant(true))();
}

class DateIdeas extends Table with Wave2SyncColumns {
  TextColumn get title => text()();

  TextColumn get category => text()();

  IntColumn get costTier => integer().withDefault(const Constant(0))();

  IntColumn get durationMin => integer()();

  /// Built-in ideas are not synchronised; only custom ideas are shared.
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
}

class DateSwipes extends Table with Wave2SyncColumns {
  TextColumn get ideaId => text()();

  TextColumn get verdict => text()();

  @override
  BoolColumn get isPrivate => boolean().withDefault(const Constant(true))();
}

@DataClassName('DateMatch')
class DateMatches extends Table with Wave2SyncColumns {
  TextColumn get ideaId => text()();

  DateTimeColumn get matchedAtUtc => dateTime()();
}

class SosSessions extends Table with Wave2SyncColumns {
  DateTimeColumn get startedAtUtc => dateTime().nullable()();

  /// Timer source of truth: survives backgrounding without relying on ticks.
  DateTimeColumn get endsAtUtc => dateTime()();

  DateTimeColumn get completedAtUtc => dateTime().nullable()();

  @override
  BoolColumn get isPrivate => boolean().withDefault(const Constant(true))();
}

/// Generic synced record for Wave 3 tools (profile, love languages, spoons,
/// Fair Play). [payload] is a JSON object owned by the tool.
class ToolEntries extends Table with Wave2SyncColumns {
  TextColumn get toolId => text()();

  TextColumn get payload => text().withDefault(const Constant('{}'))();
}

@DriftDatabase(
  tables: [
    GratitudeEntries,
    LoveMapAnswers,
    BatteryLogs,
    ImportantDates,
    CheckIns,
    NvcDrafts,
    DateIdeas,
    DateSwipes,
    DateMatches,
    SosSessions,
    ToolEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.createTable(checkIns);
          await m.createTable(nvcDrafts);
          await m.createTable(dateIdeas);
          await m.createTable(dateSwipes);
          await m.createTable(dateMatches);
          await m.createTable(sosSessions);
        }
        if (from < 3) {
          await m.createTable(toolEntries);
        }
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'couple_app',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
