import '../../app/app_controller.dart';
import '../sync/sync_models.dart';
import 'couple_methods.dart';
import 'fair_play.dart';
import 'love_languages.dart';
import 'partner_profile.dart';
import 'spoons.dart';

/// Tool helpers on top of [AppController]; all writes go through the single
/// sync repository and refresh listeners.
extension ToolsController on AppController {
  bool _mine(String author) => author == toolAuthor;

  String get toolAuthor => memberId.isEmpty ? 'local' : memberId;

  List<SyncRecord> toolRecords(String toolId) => [
    for (final r in records)
      if (r.entityType == SyncEntityTypes.toolEntry &&
          !r.isDeleted &&
          r.data['toolId'] == toolId)
        r,
  ];

  SyncRecord? _latest(String toolId, bool Function(SyncRecord) test) {
    SyncRecord? best;
    for (final r in toolRecords(toolId)) {
      if (!test(r)) continue;
      if (best == null || r.updatedAtUtc.isAfter(best.updatedAtUtc)) best = r;
    }
    return best;
  }

  Future<void> _save(
    String toolId,
    String id,
    Map<String, Object?> payload, {
    bool isPrivate = false,
  }) async {
    await dependencies.repository.saveToolEntry(
      authorDeviceId: toolAuthor,
      toolId: toolId,
      payload: payload,
      isPrivate: isPrivate,
      id: id,
      at: now.toUtc(),
    );
    await refresh();
  }

  // Profile ------------------------------------------------------------------
  PartnerProfileData get myProfile => PartnerProfileData(
    shared: PartnerProfileData.readPayload(
      _latest(profileSharedToolId, (r) => _mine(r.authorId))?.data['payload'],
    ),
    private: PartnerProfileData.readPayload(
      _latest(profilePrivateToolId, (r) => _mine(r.authorId))?.data['payload'],
    ),
  );

  Map<String, String> get partnerSharedProfile =>
      PartnerProfileData.readPayload(
        _latest(
          profileSharedToolId,
          (r) => !_mine(r.authorId),
        )?.data['payload'],
      );

  Future<void> saveMyProfile(
    Map<String, String> values,
    Set<String> sharedKeys,
  ) async {
    final data = PartnerProfileData.split(values, sharedKeys);
    await _save(profileSharedToolId, 'profile-shared-$toolAuthor', data.shared);
    await _save(
      profilePrivateToolId,
      'profile-private-$toolAuthor',
      data.private,
      isPrivate: true,
    );
  }

  // Love languages -----------------------------------------------------------
  List<LoveLanguage> loveRanking({required bool mine}) => rankingFromPayload(
    _latest(
      loveLanguagesToolId,
      (r) => _mine(r.authorId) == mine,
    )?.data['payload'],
  );

  Future<void> saveLoveLanguages(Map<LoveLanguage, int> scores) => _save(
    loveLanguagesToolId,
    'love-$toolAuthor',
    loveLanguagePayload(scores),
  );

  // Spoons -------------------------------------------------------------------
  String get todayKey {
    final d = now;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  SpoonsDay? spoonsToday({required bool mine}) {
    final r = _latest(
      spoonsToolId,
      (r) =>
          _mine(r.authorId) == mine &&
          r.data['payload'] is Map &&
          (r.data['payload'] as Map)['day'] == todayKey,
    );
    return r == null
        ? null
        : SpoonsDay.fromPayload(r.authorId, r.data['payload']);
  }

  Future<void> saveSpoons(int spoons, {required bool share, String? note}) =>
      _save(spoonsToolId, spoonsEntryId(toolAuthor, todayKey), {
        'day': todayKey,
        'spoons': spoons.clamp(0, maxSpoons),
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      }, isPrivate: !share);

  // EFT A.R.E. ---------------------------------------------------------------
  String get weekKey {
    final d = DateTime(now.year, now.month, now.day);
    final monday = d.subtract(Duration(days: d.weekday - 1));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${monday.year}-${two(monday.month)}-${two(monday.day)}';
  }

  Object? areThisWeek() => _latest(
    areToolId,
    (r) =>
        _mine(r.authorId) &&
        r.data['payload'] is Map &&
        (r.data['payload'] as Map)['week'] == weekKey,
  )?.data['payload'];

  /// Own reflection: private, never exported.
  Future<void> saveAre(int a, int r, int e) => _save(
    areToolId,
    'are-$toolAuthor-$weekKey',
    arePayload(weekKey, a, r, e),
    isPrivate: true,
  );

  // Fair Play ----------------------------------------------------------------
  Map<String, FairPlayState> get fairPlayStates {
    final result = <String, FairPlayState>{};
    final latest = <String, SyncRecord>{};
    for (final r in toolRecords(fairPlayToolId)) {
      final p = r.data['payload'];
      if (p is! Map || p['cardId'] is! String) continue;
      final id = p['cardId'] as String;
      final prev = latest[id];
      if (prev == null || r.updatedAtUtc.isAfter(prev.updatedAtUtc)) {
        latest[id] = r;
      }
    }
    for (final e in latest.entries) {
      result[e.key] = FairPlayState.fromPayload(e.value.data['payload']);
    }
    return result;
  }

  Future<void> saveFairPlay(String cardId, FairPlayState state) =>
      _save(fairPlayToolId, fairPlayEntryId(cardId), state.toPayload(cardId));
}
