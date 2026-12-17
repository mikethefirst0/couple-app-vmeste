import 'package:couple_app/core/db/app_database.dart';
import 'package:couple_app/core/db/sync_repository.dart';
import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/pairing/pairing_store.dart';
import 'package:couple_app/core/sync/sync_service.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

class TestDevice {
  TestDevice({
    required this.db,
    required this.store,
    required this.sync,
    required this.secret,
  });

  final AppDatabase db;
  final InMemoryPairingStore store;
  final SyncService sync;
  final PairingSecret secret;

  SyncRepository get repo => sync.repository;

  Future<void> close() => db.close();
}

Future<TestDevice> createTestDevice({
  required String pairId,
  required String memberId,
  required String? partnerMemberId,
  required List<int> keyBytes,
  String? displayName,
  String? partnerDisplayName,
}) async {
  // Tests intentionally open two isolated in-memory databases to model two
  // physical devices in the same process.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  final secret = PairingSecret(
    pairId: pairId,
    memberId: memberId,
    displayName: displayName,
    partnerMemberId: partnerMemberId,
    partnerDisplayName: partnerDisplayName,
    keyBytes: List.unmodifiable(keyBytes),
  );
  final store = InMemoryPairingStore(secret);
  final sync = SyncService(database: db, pairingStore: store);
  return TestDevice(db: db, store: store, sync: sync, secret: secret);
}

Future<void> importInto(TestDevice target, Uint8List package) async {
  await target.sync.importEncryptedPackage(package);
}
