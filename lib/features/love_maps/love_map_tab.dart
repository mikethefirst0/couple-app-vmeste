import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../tools/tools_screens.dart';
import 'love_maps_screen.dart';

/// «Карта» tab: Gottman questions plus the «Карта любви» about the partner
/// (delivery addresses, flowers, food, books, music).
class LoveMapTab extends StatefulWidget {
  const LoveMapTab({super.key});

  @override
  State<LoveMapTab> createState() => _LoveMapTabState();
}

class _LoveMapTabState extends State<LoveMapTab> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                key: const ValueKey('love-map-sections'),
                segments: const [
                  ButtonSegment(
                    value: 0,
                    icon: Icon(Icons.quiz_outlined),
                    label: Text('Вопросы'),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: Icon(Icons.card_giftcard_rounded),
                    label: Text('Карта любви'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (s) => setState(() => _section = s.first),
              ),
            ),
          ),
          Expanded(
            child: _section == 0
                ? const LoveMapsScreen()
                : const PartnerProfileScreen(embedded: true),
          ),
        ],
      ),
    );
  }
}
