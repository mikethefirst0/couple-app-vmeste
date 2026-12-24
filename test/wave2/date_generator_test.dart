import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:couple_app/core/dates/date_ideas.dart';
import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:couple_app/features/date_ideas/date_ideas_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';
import '../sync/sync_test_helpers.dart';

final _key = List<int>.generate(32, (i) => (i * 11 + 3) % 256);

Future<(TestDevice, TestDevice)> _pair() async {
  final a = await createTestDevice(
    pairId: 'pair-d',
    memberId: 'anya',
    partnerMemberId: 'misha',
    keyBytes: _key,
  );
  final b = await createTestDevice(
    pairId: 'pair-d',
    memberId: 'misha',
    partnerMemberId: 'anya',
    keyBytes: _key,
  );
  return (a, b);
}

Future<void> _swipe(TestDevice d, String ideaId, String verdict) async {
  await d.repo.createDateSwipe(
    id: 'swipe-${d.secret.memberId}-$ideaId',
    authorDeviceId: d.secret.memberId,
    ideaId: ideaId,
    verdict: verdict,
  );
}

Future<Set<String>> _matchIdeas(TestDevice d) async {
  final all = await d.repo.allRecords();
  return {
    for (final r in all)
      if (r.entityType == SyncEntityTypes.dateMatch && !r.isDeleted)
        r.data['ideaId'] as String,
  };
}

Future<Map<String, Object?>> _decrypt(TestDevice d, List<int> bytes) async {
  final clear = await SyncCrypto().decrypt(
    envelopeBytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    keyBytes: _key,
    expectedPairId: 'pair-d',
  );
  return jsonDecode(utf8.decode(clear)) as Map<String, Object?>;
}

void main() {
  group('date catalog', () {
    final ideas = DateIdeaItem.parseList(
      File(dateIdeasAsset).readAsStringSync(),
    );

    test('date catalog has at least 60 valid unique ideas', () {
      expect(ideas.length, greaterThanOrEqualTo(60));
      expect(ideas.map((i) => i.id).toSet().length, ideas.length);
      expect(ideas.map((i) => i.title).toSet().length, ideas.length);
      expect(ideas.any((i) => i.isRemoteFriendly), isTrue);
      for (var tier = 0; tier <= 3; tier++) {
        expect(ideas.any((i) => i.costTier == tier), isTrue);
      }
    });

    test('date filters by budget, duration, format and category', () {
      const filter = DateIdeaFilter(
        maxCostTier: 0,
        maxDurationMin: 60,
        format: DateFormatFilter.remote,
      );
      final picked = ideas.where(filter.matches).toList();
      expect(picked, isNotEmpty);
      for (final idea in picked) {
        expect(idea.costTier, 0);
        expect(idea.durationMin, lessThanOrEqualTo(60));
        expect(idea.isRemoteFriendly, isTrue);
      }
      final home = ideas.where(const DateIdeaFilter(category: 'home').matches);
      expect(home.every((i) => i.category == 'home'), isTrue);
    });
  });

  group('date hmac matching', () {
    test('hmac like hashes are deterministic per pair key', () async {
      final h1 = await dateLikeHash(_key, 'idea-001');
      final h2 = await dateLikeHash(_key, 'idea-001');
      final other = await dateLikeHash(List.filled(32, 9), 'idea-001');
      expect(h1, h2);
      expect(h1, isNot(other));
      expect(h1, isNot(contains('idea-001')));
    });

    test(
      'date match intersection is correct and skips are not revealed',
      () async {
        final (a, b) = await _pair();
        addTearDown(a.close);
        addTearDown(b.close);
        await _swipe(a, 'idea-001', swipeLike);
        await _swipe(a, 'idea-002', swipeLike);
        await _swipe(a, 'idea-003', swipeSkip);
        await _swipe(b, 'idea-001', swipeLike);
        await _swipe(b, 'idea-002', swipeSkip);
        await _swipe(b, 'idea-003', swipeLike);

        final fromA = await a.sync.exportEncryptedPackage();
        final json = await _decrypt(a, fromA);
        final text = jsonEncode(json);
        // Neither verdicts nor raw idea ids of swipes leave the device.
        expect(text, isNot(contains('skip')));
        expect(text, isNot(contains('idea-003')));
        expect(text, isNot(contains('idea-002')));
        expect((json['likeHashes'] as List).length, 2);
        final records = json['records'] as List;
        expect(
          records.where((r) => (r as Map)['entityType'] == 'dateSwipe'),
          isEmpty,
        );

        final report = await b.sync.importEncryptedPackage(fromA);
        expect(report.newMatches, 1);
        expect(await _matchIdeas(b), {'idea-001'});

        await a.sync.importEncryptedPackage(
          await b.sync.exportEncryptedPackage(),
        );
        expect(await _matchIdeas(a), {'idea-001'});
      },
    );

    test('date match exchange is idempotent', () async {
      final (a, b) = await _pair();
      addTearDown(a.close);
      addTearDown(b.close);
      await _swipe(a, 'idea-010', swipeLike);
      await _swipe(b, 'idea-010', swipeLike);
      final pkgA = await a.sync.exportEncryptedPackage();
      await b.sync.importEncryptedPackage(pkgA);
      final again = await b.sync.importEncryptedPackage(pkgA);
      expect(again.newMatches, 0);
      await a.sync.importEncryptedPackage(
        await b.sync.exportEncryptedPackage(),
      );
      await b.sync.importEncryptedPackage(
        await a.sync.exportEncryptedPackage(),
      );
      await a.sync.importEncryptedPackage(
        await b.sync.exportEncryptedPackage(),
      );
      for (final d in [a, b]) {
        final matches = (await d.repo.allRecords()).where(
          (r) => r.entityType == SyncEntityTypes.dateMatch,
        );
        expect(matches, hasLength(1));
        expect(matches.single.id, await dateMatchId(_key, 'idea-010'));
      }
    });
  });

  group('date ideas screen', () {
    final ideas = DateIdeaItem.parseList(
      File(dateIdeasAsset).readAsStringSync(),
    );

    testWidgets('date like button stores a private swipe', (tester) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        DateIdeasScreen(ideas: ideas),
        size: const Size(390, 1400),
      );
      await tester.tap(find.byKey(const ValueKey('date-like')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(h.controller.dateSwipeVerdicts[ideas.first.id], swipeLike);
      await tester.tap(find.byKey(const ValueKey('date-skip')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(h.controller.dateSwipeVerdicts[ideas[1].id], swipeSkip);
      final exported = await h.dependencies.repository.exportableRecords();
      expect(
        exported.where((r) => r.entityType == SyncEntityTypes.dateSwipe),
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('date match schedule creates an important date', (
      tester,
    ) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await h.dependencies.repository.createDateMatch(
        id: 'match-x',
        authorDeviceId: 'me-1',
        ideaId: ideas.first.id,
        matchedAtUtc: h.clock.current.toUtc(),
      );
      await h.controller.refresh();
      await h.controller.scheduleDateIdea(
        ideaTitle: ideas.first.title,
        localDate: DateTime(2026, 6, 1),
      );
      expect(h.controller.isDateIdeaPlanned(ideas.first.title), isTrue);
      await pumpScreen(tester, h, DateIdeasScreen(ideas: ideas));
      await tester.tap(find.textContaining('Совпадения'));
      await tester.pump();
      expect(find.byKey(const ValueKey('match-badge')), findsOneWidget);
      expect(find.byKey(const ValueKey('match-planned')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
