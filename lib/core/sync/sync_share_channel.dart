import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

import 'sync_models.dart';
import 'sync_service.dart';

/// The only pair sync transport for MVP (docs/DECISIONS.md #2): an encrypted
/// `.couplepkg` file handed to the system share sheet via `share_plus`.
class SyncShareChannel {
  SyncShareChannel({
    required this.syncService,
    SharePlus? sharePlus,
    String Function()? fileNameBuilder,
  }) : _sharePlus = sharePlus ?? SharePlus.instance,
       _fileNameBuilder = fileNameBuilder ?? _defaultFileName;

  static const String fileExtension = 'couplepkg';

  final SyncService syncService;
  final SharePlus _sharePlus;
  final String Function() _fileNameBuilder;

  Future<Uint8List> buildEncryptedPackage() {
    return syncService.exportEncryptedPackage();
  }

  /// Opens the system share sheet with the encrypted package as a file.
  Future<ShareResult> share({
    Rect? sharePositionOrigin,
    String? subject,
  }) async {
    final bytes = await buildEncryptedPackage();
    final fileName = '${_fileNameBuilder()}.$fileExtension';
    return _sharePlus.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            mimeType: 'application/octet-stream',
            name: fileName,
          ),
        ],
        fileNameOverrides: [fileName],
        subject: subject,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  /// Imports a package received through the share sheet / saved file.
  Future<ImportReport> importBytes(Uint8List bytes) {
    return syncService.importEncryptedPackage(bytes);
  }

  static String _defaultFileName() {
    final stamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    return 'couple-sync-$stamp';
  }
}
