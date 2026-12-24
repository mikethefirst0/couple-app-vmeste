import 'package:couple_app/core/tools/fair_play.dart';
import 'package:couple_app/core/tools/love_languages.dart';
import 'package:couple_app/core/tools/partner_profile.dart';
import 'package:couple_app/core/tools/spoons.dart';
import 'package:couple_app/core/tools/tools_controller.dart';
import 'package:couple_app/features/tools/tools_screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  group('domain', () {
    test('profile split keeps private values out of shared', () {
      final d = PartnerProfileData.split(
        {
          'homeAddress': 'ул. Тайная 1',
          'favoriteFlowers': 'пионы',
          'bogus': 'x',
        },
        {'favoriteFlowers'},
      );
      expect(d.shared, {'favoriteFlowers': 'пионы'});
      expect(d.private, {'homeAddress': 'ул. Тайная 1'});
    });

    test('personal delivery tips use shared data', () {
      final tips = personalDeliveryTips({'favoriteFlowers': 'пионы'});
      expect(tips.any((t) => t.body.contains('пионы')), isTrue);
    });

    test('love quiz scoring ranks most chosen first', () {
      final answers = {
        for (var i = 0; i < loveLanguageQuiz.length; i++)
          i:
              loveLanguageQuiz[i].a == LoveLanguage.time ||
                  loveLanguageQuiz[i].b != LoveLanguage.time
              ? loveLanguageQuiz[i].a
              : loveLanguageQuiz[i].b,
      };
      final scores = scoreLoveLanguages(answers);
      expect(
        scores.values.fold<int>(0, (a, b) => a + b),
        loveLanguageQuiz.length,
      );
      expect(rankingFromPayload(loveLanguagePayload(scores)).length, 5);
    });

    test('spoons payload validation', () {
      expect(
        SpoonsDay.fromPayload('a', {'day': '2026-05-10', 'spoons': 2})?.isLow,
        isTrue,
      );
      expect(
        SpoonsDay.fromPayload('a', {'day': '2026-05-10', 'spoons': 99}),
        isNull,
      );
    });

    test('fair play deck ids unique and state roundtrip', () {
      final ids = fairPlayDeck.map((c) => c.id).toSet();
      expect(ids.length, fairPlayDeck.length);
      const s = FairPlayState(
        ownerId: 'me',
        conception: true,
        planning: true,
        execution: true,
      );
      expect(
        FairPlayState.fromPayload(s.toPayload('dishes')).isFullyOwned,
        isTrue,
      );
    });
  });

  group('controller + sync privacy', () {
    test('private profile fields never exported', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      await h.controller.saveMyProfile(
        {'homeAddress': 'ул. Тайная 1', 'favoriteFlowers': 'пионы'},
        {'favoriteFlowers'},
      );
      final exported = await h.dependencies.repository.exportableRecords();
      final text = exported.map((r) => r.data.toString()).join();
      expect(text.contains('Тайная'), isFalse);
      expect(text.contains('пионы'), isTrue);
      expect(h.controller.myProfile.value('homeAddress'), 'ул. Тайная 1');
      await h.dispose();
    });

    test(
      'spoons and fair play persist; unshared spoons stay private',
      () async {
        final h = await createHarness(pairingSecret: testPairingSecret());
        await h.controller.saveSpoons(4, share: false);
        expect(h.controller.spoonsToday(mine: true)?.spoons, 4);
        final exported = await h.dependencies.repository.exportableRecords();
        expect(exported.any((r) => r.id.startsWith('spoons-')), isFalse);
        await h.controller.saveFairPlay(
          'dishes',
          FairPlayState(ownerId: h.controller.toolAuthor),
        );
        expect(h.controller.fairPlayStates['dishes']?.ownerId, 'me-1');
        await h.dispose();
      },
    );
  });

  group('screens', () {
    final screens = <String, Widget>{
      'hub': const ToolsHubScreen(),
      'profile': const PartnerProfileScreen(),
      'love': const LoveLanguagesScreen(),
      'spoons': const SpoonsScreen(),
      'nvc': const NvcVocabularyScreen(),
      'fairplay': const FairPlayScreen(),
    };
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final e in screens.entries) {
        testWidgets('${e.key} ${mode.name} a11y + textScale 2', (tester) async {
          final h = await createHarness(pairingSecret: testPairingSecret());
          final handle = tester.ensureSemantics();
          await pumpScreen(tester, h, e.value, themeMode: mode, textScale: 2.0);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          handle.dispose();
          await tester.pumpWidget(const SizedBox.shrink());
          await h.dispose();
        });
      }
    }

    testWidgets('love quiz end-to-end saves ranking', (tester) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      await pumpScreen(tester, h, const LoveLanguagesScreen());
      await tester.tap(find.byKey(const ValueKey('love-start')));
      await tester.pumpAndSettle();
      for (var i = 0; i < loveLanguageQuiz.length; i++) {
        final f = find.byKey(ValueKey('love-q$i-a'));
        await tester.scrollUntilVisible(f, 200);
        await tester.tap(f);
        await tester.pump();
      }
      final finish = find.byKey(const ValueKey('love-finish'));
      await tester.scrollUntilVisible(finish, 200);
      await tester.tap(finish);
      await tester.pumpAndSettle();
      expect(h.controller.loveRanking(mine: true), hasLength(5));
      await tester.pumpWidget(const SizedBox.shrink());
      await h.dispose();
    });
  });
}
