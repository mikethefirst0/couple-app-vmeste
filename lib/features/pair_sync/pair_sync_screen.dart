import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/pairing/pairing_models.dart';
import '../../core/sync/personal_backup.dart';
import '../../core/sync/sync_crypto.dart';
import '../../core/sync/sync_models.dart';
import '../../core/theme/app_tokens.dart';
import '../pairing/pairing_qr_view.dart';
import '../../shared/widgets/warmth_tree_card.dart';
import '../pairing/pairing_scanner_view.dart';

/// "Пара и синхронизация": consent-first QR/LDR pairing, encrypted export and
/// import over the single share channel, personal backup and preferences.
class PairSyncScreen extends StatefulWidget {
  const PairSyncScreen({super.key});

  @override
  State<PairSyncScreen> createState() => _PairSyncScreenState();
}

class _PairSyncScreenState extends State<PairSyncScreen> {
  final TextEditingController _pairingCodeController = TextEditingController();
  final TextEditingController _importController = TextEditingController();
  final TextEditingController _backupPasswordController =
      TextEditingController();
  final TextEditingController _backupInputController = TextEditingController();

  bool _pairingConsent = false;
  bool _showScanner = false;
  bool _creatingInvite = false;
  bool _accepting = false;
  bool _exporting = false;
  bool _importing = false;
  bool _backupBusy = false;

  String? _pairingError;
  String? _syncMessage;
  String? _syncError;
  String? _outgoingPackage;
  ImportReport? _importReport;
  String? _lastBackup;
  String? _backupMessage;
  String? _backupError;

  @override
  void dispose() {
    _pairingCodeController.dispose();
    _importController.dispose();
    _backupPasswordController.dispose();
    _backupInputController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  Future<void> _copyText(String text, String confirmation) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _showSnack(confirmation);
  }

  Future<void> _createInvitation(AppController controller) async {
    if (_creatingInvite || !_pairingConsent) return;
    setState(() {
      _creatingInvite = true;
      _pairingError = null;
    });
    try {
      await controller.createPairingInvitation();
      if (!mounted) return;
      setState(() => _creatingInvite = false);
      unawaited(MotionHaptics.mediumImpact());
      _showSnack('Приглашение готово');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _creatingInvite = false;
        _pairingError = _friendlyPairingError(error);
      });
    }
  }

  Future<void> _acceptCode(AppController controller) async {
    if (_accepting) return;
    final code = _pairingCodeController.text.trim();
    if (code.isEmpty) {
      setState(() => _pairingError = 'Вставьте код приглашения партнёра.');
      return;
    }
    setState(() {
      _accepting = true;
      _pairingError = null;
    });
    try {
      await controller.acceptPairingCode(code);
      if (!mounted) return;
      _pairingCodeController.clear();
      setState(() => _accepting = false);
      unawaited(MotionHaptics.mediumImpact());
      _showSnack('Пара соединена');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _accepting = false;
        _pairingError = _friendlyPairingError(error);
      });
    }
  }

  Future<void> _unpair(AppController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Отвязать пару?'),
        content: const Text(
          'Общий ключ шифрования будет удалён с этого устройства. '
          'Локальные записи останутся, но для нового обмена понадобится '
          'новое сопряжение.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            key: const ValueKey('pairing-unpair-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Отвязать'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await controller.unpair();
      if (!mounted) return;
      setState(() {
        _outgoingPackage = null;
        _importReport = null;
        _syncMessage = null;
        _syncError = null;
        _pairingConsent = false;
        _showScanner = false;
      });
      _showSnack('Пара отвязана');
    } catch (_) {
      if (!mounted) return;
      setState(() => _pairingError = 'Не удалось отвязать пару.');
    }
  }

  Future<void> _sharePackage(AppController controller) async {
    if (_exporting) return;
    setState(() {
      _exporting = true;
      _syncError = null;
      _syncMessage = null;
    });
    try {
      Rect? origin;
      final box = context.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        origin = box.localToGlobal(Offset.zero) & box.size;
      }
      await controller.shareEncryptedPackage(sharePositionOrigin: origin);
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _syncMessage =
            'Зашифрованный пакет передан в системное меню «Поделиться».';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _syncError = _friendlySyncError(error);
      });
    }
  }

  Future<void> _prepareOutgoing(AppController controller) async {
    if (_exporting) return;
    setState(() {
      _exporting = true;
      _syncError = null;
      _syncMessage = null;
    });
    try {
      final bytes = await controller.exportEncryptedPackage();
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _outgoingPackage = base64Encode(bytes);
        _syncMessage = 'Пакет готов. Скопируйте его и передайте партнёру удобным способом.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _syncError = _friendlySyncError(error);
      });
    }
  }

  Future<void> _importPackage(AppController controller) async {
    if (_importing) return;
    final raw = _importController.text;
    if (raw.trim().isEmpty) {
      setState(() {
        _syncError = 'Вставьте зашифрованный пакет от партнёра.';
        _importReport = null;
      });
      return;
    }
    setState(() {
      _importing = true;
      _syncError = null;
      _syncMessage = null;
      _importReport = null;
    });
    try {
      final report = await controller.importPackageText(raw);
      if (!mounted) return;
      _importController.clear();
      setState(() {
        _importing = false;
        _importReport = report;
      });
      if (report.added > 0) unawaited(MotionHaptics.heavyImpact());
      _showSnack('Импорт завершён');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _importing = false;
        _syncError = _friendlySyncError(error);
      });
    }
  }

  Future<void> _createBackup(AppController controller) async {
    if (_backupBusy) return;
    final password = _backupPasswordController.text;
    setState(() {
      _backupBusy = true;
      _backupError = null;
      _backupMessage = null;
    });
    try {
      final backup = await controller.createPersonalBackup(password);
      if (!mounted) return;
      setState(() {
        _backupBusy = false;
        _lastBackup = backup;
        _backupMessage =
            'Личный бэкап создан. Скопируйте его в надёжное место: '
            'без пароля восстановить данные нельзя.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _backupBusy = false;
        _backupError = _friendlyBackupError(error);
      });
    }
  }

  Future<void> _restoreBackup(AppController controller) async {
    if (_backupBusy) return;
    final input = _backupInputController.text.trim().isEmpty
        ? (_lastBackup ?? '')
        : _backupInputController.text;
    if (input.trim().isEmpty) {
      setState(() {
        _backupError = 'Вставьте текст личного бэкапа.';
        _backupMessage = null;
      });
      return;
    }
    setState(() {
      _backupBusy = true;
      _backupError = null;
      _backupMessage = null;
    });
    try {
      final report = await controller.restorePersonalBackup(
        input,
        _backupPasswordController.text,
      );
      if (!mounted) return;
      setState(() {
        _backupBusy = false;
        _backupMessage =
            'Бэкап восстановлен. Добавлено: ${report.added}, '
            'обновлено: ${report.updated}, пропущено: ${report.skipped}.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _backupBusy = false;
        _backupError = _friendlyBackupError(error);
      });
    }
  }

  static String _friendlyPairingError(Object error) {
    if (error is InvalidPairingCodeException) {
      return 'Код сопряжения не подошёл. Проверьте, что скопировали его '
          'целиком, и попробуйте снова.';
    }
    return 'Не удалось выполнить сопряжение. Проверьте код и попробуйте снова.';
  }

  static String _friendlySyncError(Object error) {
    if (error is MissingSyncKeyException) {
      return 'Ключ шифрования пары ещё не создан. Создайте приглашение или '
          'примите код партнёра.';
    }
    if (error is SyncAuthenticationException) {
      return 'Не удалось расшифровать пакет: неверный ключ пары или '
          'повреждённые данные.';
    }
    if (error is InvalidSyncPackageException) {
      return 'Пакет синхронизации повреждён или не подходит к этой паре.';
    }
    return 'Не удалось обменяться пакетом. Проверьте данные и попробуйте снова.';
  }

  static String _friendlyBackupError(Object error) {
    if (error is PersonalBackupException) return error.message;
    return 'Не удалось выполнить операцию с личным бэкапом.';
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final pending = controller.pendingInvitation;
    final errorStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.error,
      fontWeight: FontWeight.w600,
    );
    final okStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w600,
    );

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const ValueKey('pair-sync-list'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WarmthTreeCard(key: ValueKey('pair-warmth-card')),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Пара и синхронизация',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Данные остаются на устройствах. Обмен идёт одним зашифрованным '
              'пакетом через системное меню «Поделиться».',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Pairing status or invitation.
            Card(
              key: const ValueKey('pairing-card'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      controller.isPaired
                          ? 'Пара соединена'
                          : 'Сопряжение пары',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    if (controller.isPaired) ...[
                      Text(
                        'Вы вместе с ${controller.partnerLabel}. '
                        'Общий ключ хранится только в защищённом хранилище '
                        'устройства.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton(
                        key: const ValueKey('pairing-unpair-button'),
                        onPressed: () => _unpair(controller),
                        child: const Text('Отвязать пару'),
                      ),
                    ] else ...[
                      Text(
                        'Создайте приглашение и покажите QR-код или отправьте '
                        'код для LDR. Сопряжение происходит только с вашего '
                        'согласия.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (pending != null) ...[
                        Center(child: PairingQrView(payload: pending)),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton(
                          key: const ValueKey('pairing-copy-code'),
                          onPressed: () => _copyText(
                            pending.encode(),
                            'Код приглашения скопирован',
                          ),
                          child: const Text('Копировать код'),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Ждём партнёра. Пока он не присоединился, записи можно '
                          'готовить локально.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ] else ...[
                        CheckboxListTile(
                          key: const ValueKey('pairing-consent'),
                          value: _pairingConsent,
                          onChanged: (value) {
                            setState(() => _pairingConsent = value ?? false);
                          },
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            'Я согласен(на) создать приглашение и передать ключ '
                            'партнёру только выбранным способом.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        FilledButton(
                          key: const ValueKey('pairing-create-button'),
                          onPressed: _pairingConsent && !_creatingInvite
                              ? () => _createInvitation(controller)
                              : null,
                          child: Text(
                            _creatingInvite
                                ? 'Создаём приглашение…'
                                : 'Создать приглашение',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Принять приглашение',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        key: const ValueKey('pairing-code-input'),
                        controller: _pairingCodeController,
                        minLines: 2,
                        maxLines: 4,
                        onChanged: (_) {
                          if (_pairingError != null) {
                            setState(() => _pairingError = null);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Код приглашения',
                          hintText: 'coupleapp://pair?...',
                          filled: true,
                          fillColor: colors.surfaceBase,
                          border: OutlineInputBorder(
                            borderRadius: AppRadii.cardBorder,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FilledButton.tonal(
                        key: const ValueKey('pairing-accept-button'),
                        onPressed: _accepting
                            ? null
                            : () => _acceptCode(controller),
                        child: Text(
                          _accepting ? 'Принимаем…' : 'Присоединиться',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      OutlinedButton(
                        key: const ValueKey('pairing-scan-toggle'),
                        onPressed: () =>
                            setState(() => _showScanner = !_showScanner),
                        child: Text(
                          _showScanner ? 'Скрыть сканер' : 'Сканировать QR-код',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (_showScanner) ...[
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          height: 260,
                          child: PairingScannerView(
                            onCode: (code) async {
                              _pairingCodeController.text = code;
                              await _acceptCode(controller);
                              if (mounted) {
                                setState(() => _showScanner = false);
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                    if (_pairingError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _pairingError!,
                        key: const ValueKey('pairing-error'),
                        style: errorStyle,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Encrypted sync package.
            Card(
              key: const ValueKey('sync-card'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Обмен пакетом',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Пакет шифруется AES-256-GCM ключом пары. Приватные записи '
                      'в него не попадают.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      key: const ValueKey('sync-share-button'),
                      onPressed: _exporting
                          ? null
                          : () => _sharePackage(controller),
                      child: Text(
                        _exporting
                            ? 'Готовим пакет…'
                            : 'Поделиться зашифрованным пакетом',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton(
                      key: const ValueKey('sync-prepare-button'),
                      onPressed: _exporting
                          ? null
                          : () => _prepareOutgoing(controller),
                      child: const Text(
                        'Подготовить пакет текстом',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (_outgoingPackage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 140),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: colors.surfaceTinted,
                          borderRadius: AppRadii.buttonBorder,
                        ),
                        child: SingleChildScrollView(
                          child: SelectableText(
                            _outgoingPackage!,
                            key: const ValueKey('sync-outgoing-package'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      OutlinedButton(
                        key: const ValueKey('sync-copy-package-button'),
                        onPressed: () => _copyText(
                          _outgoingPackage!,
                          'Зашифрованный пакет скопирован',
                        ),
                        child: const Text('Копировать пакет'),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Импорт от партнёра',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      key: const ValueKey('sync-import-field'),
                      controller: _importController,
                      minLines: 2,
                      maxLines: 4,
                      onChanged: (_) {
                        if (_syncError != null) {
                          setState(() => _syncError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Зашифрованный пакет',
                        hintText: 'Вставьте JSON или base64 пакета',
                        filled: true,
                        fillColor: colors.surfaceBase,
                        border: OutlineInputBorder(
                          borderRadius: AppRadii.cardBorder,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FilledButton.tonal(
                      key: const ValueKey('sync-import-button'),
                      onPressed: _importing
                          ? null
                          : () => _importPackage(controller),
                      child: Text(
                        _importing ? 'Импортируем…' : 'Импортировать пакет',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (_importReport != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Импорт завершён. Добавлено: ${_importReport!.added} · '
                        'Обновлено: ${_importReport!.updated} · '
                        'Пропущено: ${_importReport!.skipped}'
                        '${_importReport!.skippedPrivate > 0 ? ' · Приватных отклонено: ${_importReport!.skippedPrivate}' : ''}',
                        key: const ValueKey('sync-import-report'),
                        style: okStyle,
                      ),
                    ],
                    if (_syncMessage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _syncMessage!,
                        key: const ValueKey('sync-message'),
                        style: okStyle,
                      ),
                    ],
                    if (_syncError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _syncError!,
                        key: const ValueKey('sync-error'),
                        style: errorStyle,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Personal encrypted backup.
            Card(
              key: const ValueKey('backup-card'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Личный бэкап',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Включает и приватные записи. Шифруется отдельным паролем '
                      '(PBKDF2 + AES-256-GCM), а не общим ключом пары.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      key: const ValueKey('backup-password-field'),
                      controller: _backupPasswordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Пароль бэкапа',
                        helperText: 'Не короче 8 символов',
                        filled: true,
                        fillColor: colors.surfaceBase,
                        border: OutlineInputBorder(
                          borderRadius: AppRadii.cardBorder,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton(
                      key: const ValueKey('backup-create-button'),
                      onPressed: _backupBusy
                          ? null
                          : () => _createBackup(controller),
                      child: Text(
                        _backupBusy ? 'Обрабатываем…' : 'Создать личный бэкап',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (_lastBackup != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 140),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: colors.surfaceTinted,
                          borderRadius: AppRadii.buttonBorder,
                        ),
                        child: SingleChildScrollView(
                          child: SelectableText(
                            _lastBackup!,
                            key: const ValueKey('backup-output'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      OutlinedButton(
                        key: const ValueKey('backup-copy-button'),
                        onPressed: () =>
                            _copyText(_lastBackup!, 'Личный бэкап скопирован'),
                        child: const Text('Копировать бэкап'),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      key: const ValueKey('backup-input-field'),
                      controller: _backupInputController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Текст бэкапа для восстановления',
                        filled: true,
                        fillColor: colors.surfaceBase,
                        border: OutlineInputBorder(
                          borderRadius: AppRadii.cardBorder,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FilledButton.tonal(
                      key: const ValueKey('backup-restore-button'),
                      onPressed: _backupBusy
                          ? null
                          : () => _restoreBackup(controller),
                      child: Text(
                        _backupBusy
                            ? 'Обрабатываем…'
                            : 'Восстановить из бэкапа',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (_backupMessage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _backupMessage!,
                        key: const ValueKey('backup-message'),
                        style: okStyle,
                      ),
                    ],
                    if (_backupError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _backupError!,
                        key: const ValueKey('backup-error'),
                        style: errorStyle,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Preferences.
            Card(
              key: const ValueKey('settings-card'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Настройки',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Тема',
                        filled: true,
                        fillColor: colors.surfaceBase,
                        border: OutlineInputBorder(
                          borderRadius: AppRadii.cardBorder,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ThemeMode>(
                          key: const ValueKey('settings-theme-dropdown'),
                          value: controller.preferences.themeMode,
                          isExpanded: true,
                          itemHeight: null,
                          items: const [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text('Как в системе'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text('Светлая'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text('Тёмная'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              unawaited(controller.setThemeMode(value));
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SwitchListTile(
                      key: const ValueKey('settings-animations-switch'),
                      value: controller.preferences.animationsEnabled,
                      onChanged: (value) {
                        unawaited(controller.setAnimationsEnabled(value));
                      },
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Анимации',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        'Выключите, если движение мешает или вы предпочитаете '
                        'мгновенные переходы.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    SwitchListTile(
                      key: const ValueKey('settings-haptics-switch'),
                      value: controller.preferences.hapticsEnabled,
                      onChanged: (value) {
                        unawaited(controller.setHapticsEnabled(value));
                      },
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Вибрация',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        'Тактильный отклик при выборе и важных шагах.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
