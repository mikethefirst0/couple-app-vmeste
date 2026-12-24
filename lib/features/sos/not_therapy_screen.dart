import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/sos/sos_models.dart';
import '../../core/theme/app_tokens.dart';

const String helpContactsAsset = 'assets/help/contacts.json';

/// "Это не терапия": disclaimer plus offline help contacts read from
/// [helpContactsAsset]. Only owner-verified numbers are displayed.
class NotTherapyScreen extends StatefulWidget {
  const NotTherapyScreen({super.key});

  @override
  State<NotTherapyScreen> createState() => _NotTherapyScreenState();
}

class _NotTherapyScreenState extends State<NotTherapyScreen> {
  Future<List<HelpContact>>? _contacts;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _contacts ??= DefaultAssetBundle.of(context)
        .loadString(helpContactsAsset)
        .then(HelpContact.parseList);
  }

  Future<void> _copy(String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Номер $phone скопирован'),
          duration: Motion.snackDuration,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.sosSurface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text('Это не терапия', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const ValueKey('not-therapy-list'),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              'Приложение помогает сделать паузу и бережно вернуться к '
              'разговору. Оно не заменяет психолога, психотерапевта или врача '
              'и не ставит диагнозов.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Если кому-то угрожает опасность — звоните в экстренные службы.',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FutureBuilder<List<HelpContact>>(
              future: _contacts,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Не удалось прочитать список контактов. Экстренные '
                    'службы: 112.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface,
                    ),
                  );
                }
                final contacts = snapshot.data;
                if (contacts == null) {
                  return const SizedBox(height: 48);
                }
                final verified = contacts.where((c) => c.isVerified).toList();
                final pending = contacts.length - verified.length;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final contact in verified)
                      Card(
                        key: ValueKey('help-contact-${contact.phone}'),
                        color: colors.surfaceElevated,
                        child: ListTile(
                          leading: Icon(
                            Icons.phone_rounded,
                            color: colors.onSurface,
                          ),
                          title: Text(
                            contact.name,
                            style: TextStyle(color: colors.onSurface),
                          ),
                          subtitle: Text(
                            '${contact.phone} · ${contact.hours}',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                          trailing: IconButton(
                            tooltip: 'Скопировать номер',
                            onPressed: () => _copy(contact.phone),
                            icon: Icon(
                              Icons.copy_rounded,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    if (pending > 0) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Другие номера помощи появятся после проверки '
                        'владельцем приложения.',
                        key: const ValueKey('help-contacts-pending'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
