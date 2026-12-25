import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tools/repair_phrases.dart';
import '../../core/tools/tools_controller.dart';
import '../../shared/widgets/tool_tile.dart';

/// «Фразы примирения»: tap a phrase to copy it, add own phrases.
class RepairPhrasesScreen extends StatelessWidget {
  const RepairPhrasesScreen({super.key});

  void _copy(BuildContext context, String phrase) {
    Clipboard.setData(ClipboardData(text: phrase));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Скопировано: «$phrase»')));
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final own = controller.customItems(CustomKinds.repair);
    final scheme = Theme.of(context).colorScheme;
    final seed = controller.now.difference(DateTime(2026)).inDays;
    return Scaffold(
      appBar: AppBar(title: const Text('Фразы примирения')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('repair-add'),
        onPressed: () async {
          final r = await showAddItemDialog(
            context,
            title: 'Своя фраза',
            label: 'Фраза, которая вас мирит',
          );
          if (r != null) {
            await controller.addCustomItem(CustomKinds.repair, r.text);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Своя фраза'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          96,
        ),
        children: [
          const ToolValueBanner(
            'Одна фраза вовремя гасит ссору лучше долгих объяснений.',
          ),
          AffirmationCard(phrase: repairPhraseFor(seed), title: 'Фраза дня'),
          if (own.isNotEmpty)
            ToolSection(
              title: 'Мои фразы',
              accent: scheme.primary,
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final item in own)
                    InputChip(
                      label: Text(item.text),
                      onPressed: () => _copy(context, item.text),
                      onDeleted: () => controller.deleteCustomItem(item),
                      deleteButtonTooltipMessage: 'Удалить',
                    ),
                ],
              ),
            ),
          for (final c in repairCategories)
            ToolSection(
              title: c.title,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.hint,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final phrase in c.phrases)
                        ActionChip(
                          label: Text(phrase),
                          onPressed: () => _copy(context, phrase),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          Text(
            repairSource,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
