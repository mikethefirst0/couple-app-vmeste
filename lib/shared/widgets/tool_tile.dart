import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Two-layer shadows (tight contact + soft ambient), Refactoring UI style.
abstract final class AppShadows {
  static List<BoxShadow> sm(Color base) => [
    BoxShadow(
      color: base.withValues(alpha: 0.10),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: base.withValues(alpha: 0.06),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> md(Color base) => [
    BoxShadow(
      color: base.withValues(alpha: 0.12),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: base.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
}

/// Icon inside a tinted rounded container.
class ToolIconBadge extends StatelessWidget {
  const ToolIconBadge({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color, size: 26),
    );
  }
}

/// Card with an accent left edge, soft gradient wash and layered shadow.
class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final surface = scheme.surfaceContainerLow;
    return Semantics(
      button: onTap != null,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadii.cardBorder,
          boxShadow: AppShadows.sm(scheme.shadow),
        ),
        child: Material(
          color: surface,
          borderRadius: AppRadii.cardBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: accent, width: 4)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [accent.withValues(alpha: 0.10), surface],
                ),
              ),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  ToolIconBadge(icon: icon, color: accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          subtitle,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Section card for tool screens.
class ToolSection extends StatelessWidget {
  const ToolSection({
    super.key,
    required this.title,
    required this.child,
    this.accent,
  });

  final String title;
  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadii.cardBorder,
        boxShadow: AppShadows.sm(scheme.shadow),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.cardBorder,
        child: Material(
          color: scheme.surfaceContainerLow,
          child: Container(
            decoration: BoxDecoration(
              border: accent == null
                  ? null
                  : Border(left: BorderSide(color: accent!, width: 4)),
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.sm),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One short line on top of a tool: what practical value it gives.
class ToolValueBanner extends StatelessWidget {
  const ToolValueBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('tool-value-banner'),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadii.buttonBorder,
      ),
      child: Row(
        children: [
          Icon(Icons.bolt_rounded, color: scheme.onPrimaryContainer, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Result of [showAddItemDialog].
class AddItemResult {
  const AddItemResult(this.text, this.extra, this.shared);

  final String text;
  final String extra;
  final bool shared;
}

/// Small dialog to add an own item; optional second field and share switch.
Future<AddItemResult?> showAddItemDialog(
  BuildContext context, {
  required String title,
  required String label,
  String? extraLabel,
  bool? sharedDefault,
}) {
  final text = TextEditingController();
  final extra = TextEditingController();
  var shared = sharedDefault ?? false;
  return showDialog<AddItemResult>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('add-item-text'),
                controller: text,
                autofocus: true,
                maxLength: 200,
                decoration: InputDecoration(labelText: label),
              ),
              if (extraLabel != null)
                TextField(
                  key: const ValueKey('add-item-extra'),
                  controller: extra,
                  maxLength: 500,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(labelText: extraLabel),
                ),
              if (sharedDefault != null)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Видно партнёру'),
                  value: shared,
                  onChanged: (v) => setState(() => shared = v),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          FilledButton(
            key: const ValueKey('add-item-save'),
            onPressed: () =>
                Navigator.of(context)
                    .pop(AddItemResult(text.text, extra.text, shared)),
            child: const Text('Добавить'),
          ),
        ],
      ),
    ),
  ).whenComplete(() {
    text.dispose();
    extra.dispose();
  });
}

/// Warm one-line affirmation card (repair phrase).
class AffirmationCard extends StatelessWidget {
  const AffirmationCard({
    super.key,
    required this.phrase,
    this.title = 'Фраза-мостик',
  });

  final String phrase;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('affirmation-card'),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.tertiaryContainer, scheme.primaryContainer],
        ),
        borderRadius: AppRadii.cardBorder,
      ),
      child: Row(
        children: [
          Icon(
            Icons.format_quote_rounded,
            color: scheme.onTertiaryContainer,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: scheme.onTertiaryContainer),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '«$phrase»',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
