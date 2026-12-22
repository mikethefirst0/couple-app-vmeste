import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/db/app_database.dart';
import '../core/db/sync_repository.dart';
import '../core/pairing/pairing_models.dart';
import '../core/pairing/pairing_service.dart';
import '../core/pairing/pairing_store.dart';
import '../core/preferences/app_preferences.dart';
import '../core/profile/profile_store.dart';
import '../core/reminders/local_reminder_scheduler.dart';
import '../core/sync/personal_backup.dart';
import '../core/sync/sync_service.dart';
import '../core/sync/sync_share_channel.dart';

/// Explicit dependency container so every screen and test can run local-first
/// without platform plugins or cloud services.
class AppDependencies {
  AppDependencies({
    required this.database,
    required this.repository,
    required this.pairingStore,
    required this.pairingService,
    required this.syncService,
    required this.shareChannel,
    required this.personalBackup,
    required this.profileStore,
    required this.preferencesStore,
    required this.reminderScheduler,
    required this.now,
    required this.uuid,
  });

  final AppDatabase database;
  final SyncRepository repository;
  final PairingStore pairingStore;
  final PairingService pairingService;
  final SyncService syncService;
  final SyncShareChannel shareChannel;
  final PersonalBackupService personalBackup;
  final ProfileStore profileStore;
  final AppPreferencesStore preferencesStore;
  final LocalReminderScheduler reminderScheduler;
  final DateTime Function() now;
  final Uuid uuid;

  static AppDependencies local({DateTime Function()? now}) {
    final clock = now ?? DateTime.now;
    final database = AppDatabase();
    final pairingStore = SecurePairingStore();
    final repository = SyncRepository(database, now: clock);
    final syncService = SyncService(
      database: database,
      pairingStore: pairingStore,
      repository: repository,
      now: clock,
    );
    return AppDependencies(
      database: database,
      repository: repository,
      pairingStore: pairingStore,
      pairingService: PairingService(store: pairingStore),
      syncService: syncService,
      shareChannel: SyncShareChannel(syncService: syncService),
      personalBackup: PersonalBackupService(
        database: database,
        repository: repository,
        now: clock,
      ),
      profileStore: SecureProfileStore(),
      preferencesStore: SecureAppPreferencesStore(),
      reminderScheduler: const LocalReminderScheduler(),
      now: clock,
      uuid: const Uuid(),
    );
  }

  Future<void> close() => database.close();
}

/// Helper for tests and previews: builds in-memory stores and a lightweight
/// database executor. Pass [executor] (for example `NativeDatabase.memory()`
/// wrapped in `DatabaseConnection`) to isolate the database per test.
AppDependencies memoryDependencies({
  required QueryExecutor executor,
  PairingStore? pairingStore,
  ProfileStore? profileStore,
  AppPreferencesStore? preferencesStore,
  DateTime Function()? now,
  Uuid? uuid,
}) {
  final clock = now ?? DateTime.now;
  final database = AppDatabase(executor);
  final pairStore = pairingStore ?? InMemoryPairingStore();
  final repository = SyncRepository(database, now: clock);
  final syncService = SyncService(
    database: database,
    pairingStore: pairStore,
    repository: repository,
    now: clock,
  );
  return AppDependencies(
    database: database,
    repository: repository,
    pairingStore: pairStore,
    pairingService: PairingService(store: pairStore),
    syncService: syncService,
    shareChannel: SyncShareChannel(syncService: syncService),
    personalBackup: PersonalBackupService(
      database: database,
      repository: repository,
      now: clock,
    ),
    profileStore: profileStore ?? InMemoryProfileStore(),
    preferencesStore: preferencesStore ?? InMemoryAppPreferencesStore(),
    reminderScheduler: const LocalReminderScheduler(),
    now: clock,
    uuid: uuid ?? const Uuid(),
  );
}

/// Maps a sync record author id to the current member id.
bool isSameMember(String authorId, String memberId) =>
    authorId.isNotEmpty && authorId == memberId;

/// Returns a pairing payload helper safe against a null secret.
PairingPayload? invitationPayloadOf(PairingSecret? secret) {
  if (secret == null || secret.isPaired) return null;
  return PairingService.payloadFromSecret(secret);
}
