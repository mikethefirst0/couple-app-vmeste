import 'package:couple_app/app/app_routes.dart';
import 'package:couple_app/core/dates/date_ideas.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';
import '../sync/sync_test_helpers.dart';

final _key = List<int>.generate(32, (i) => (i * 5 + 1) % 256);

void main() {
  group('deep links', () {
    test('notification deep links resolve to registered routes', () {
      expect(AppRoutes.routeForDeepLink('coupleapp://open/sos'), AppRoutes.sos);
      expect(
        AppRoutes.routeForDeepLink('coupleapp://open/check-in'),
        AppRoutes.checkIn,
      );
      expect(
        AppRoutes.routeForDeepLink('coupleapp://open/date-ideas'),
        AppRoutes.dateIdeas,
      );
      expect(AppRoutes.routeForDeepLink('coupleapp://open/dates'), '/dates');
      expect(AppRoutes.routeForDeepLink('/nvc'), AppRoutes.nvcTrainer);
      expect(AppRoutes.routeForDeepLink('coupleapp://open/evil'), '/home');
      expect(AppRoutes.routeForDeepLink('/unknown'), '/home');
      expect(AppRoutes.routeForDeepLink(null), '/home');
    });

    testWidgets('home quick actions and SOS open in one tap', (tester) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await pumpCoupleApp(tester, h);
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.byKey(const ValueKey('home-quick-checkin')), findsOneWidget);
      await tester.tap(find.text('Инструменты'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tool-nvc-trainer')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('tool-date-ideas')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('tool-date-ideas')), findsOneWidget);
      // SOS pause moved from Home to the Tools tab (user request).
      expect(find.byKey(const ValueKey('home-sos-button')), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('tool-sos')),
        -200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tool-sos')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byKey(const ValueKey('sos-screen')), findsOneWidget);
      expect(h.controller.isSosActive, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  test('offline gap 3 weeks with wave 2 entities converges', () async {
    final a = await createTestDevice(
      pairId: 'pair-g',
      memberId: 'anya',
      partnerMemberId: 'misha',
      keyBytes: _key,
    );
    final b = await createTestDevice(
      pairId: 'pair-g',
      memberId: 'misha',
      partnerMemberId: 'anya',
      keyBytes: _key,
    );
    addTearDown(a.close);
    addTearDown(b.close);
    final start = DateTime.utc(2026, 3, 1, 9);
    for (var day = 0; day < 21; day++) {
      final at = start.add(Duration(days: day));
      final dayKey = at.toIso8601String().substring(0, 10);
      await a.repo.saveCheckIn(
        authorDeviceId: 'anya',
        day: dayKey,
        moodScore: 1 + day % 5,
        energyScore: 1 + (day + 2) % 5,
        sharedAtUtc: day.isEven ? at : null,
        at: at,
      );
      await b.repo.saveCheckIn(
        authorDeviceId: 'misha',
        day: dayKey,
        moodScore: 1 + (day + 1) % 5,
        energyScore: 3,
        sharedAtUtc: at,
        at: at,
      );
      if (day % 3 == 0) {
        final ideaId = 'idea-${(day + 1).toString().padLeft(3, '0')}';
        for (final d in [a, b]) {
          await d.repo.createDateSwipe(
            id: 'swipe-${d.secret.memberId}-$ideaId',
            authorDeviceId: d.secret.memberId,
            ideaId: ideaId,
            verdict: d == b && day == 9 ? swipeSkip : swipeLike,
            at: at,
          );
        }
      }
      await a.repo.createSosSession(
        authorDeviceId: 'anya',
        endsAtUtc: at.add(const Duration(minutes: 20)),
        at: at,
      );
    }
    final draft = await a.repo.saveNvcDraft(
      authorDeviceId: 'anya',
      observation: 'Мы не созванивались три дня',
      feeling: 'Мне грустно',
      need: 'Мне важна близость',
      request: 'Давай созвонимся в субботу?',
      step: 3,
      at: start,
    );
    await a.repo.sendNvcDraft(
      draft.id,
      at: start.add(const Duration(days: 20)),
    );

    for (var round = 0; round < 2; round++) {
      await b.sync.importEncryptedPackage(
        await a.sync.exportEncryptedPackage(),
      );
      await a.sync.importEncryptedPackage(
        await b.sync.exportEncryptedPackage(),
      );
    }

    Future<Set<String>> sharedIds(TestDevice d) async => {
      for (final r in await d.repo.exportableRecords())
        '${r.entityType}:${r.id}:${r.updatedAtUtc.toIso8601String()}',
    };
    expect(await sharedIds(a), await sharedIds(b));

    final aAll = await a.repo.allRecords();
    final bAll = await b.repo.allRecords();
    // Private entities never crossed devices.
    expect(
      bAll.where(
        (r) =>
            r.entityType == SyncEntityTypes.sosSession ||
            (r.entityType == SyncEntityTypes.dateSwipe && r.authorId == 'anya'),
      ),
      isEmpty,
    );
    expect(
      bAll.where(
        (r) =>
            r.entityType == SyncEntityTypes.checkIn &&
            r.authorId == 'anya' &&
            r.data['sharedAtUtc'] == null,
      ),
      isEmpty,
    );
    // 7 swipe days, one skipped by Misha -> 6 matches on both sides.
    for (final all in [aAll, bAll]) {
      expect(
        all.where((r) => r.entityType == SyncEntityTypes.dateMatch),
        hasLength(6),
      );
    }
    expect(
      bAll.where((r) => r.entityType == SyncEntityTypes.nvcDraft),
      hasLength(1),
    );
  });
}
