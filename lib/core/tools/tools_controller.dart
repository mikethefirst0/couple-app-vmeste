import '../../app/app_controller.dart';
import '../sync/sync_models.dart';
import 'couple_methods.dart';
import 'fair_play.dart';
import 'love_languages.dart';
import 'partner_profile.dart';

/// Tool helpers on top of [AppController]; all writes go through the single
/// sync repository and refresh listeners.
/// A user-added item (own Fair Play card, own feeling word, own love-map
/// field, own repair phrase).
class CustomItem {
  const CustomItem({
    required this.id,
    required this.authorId,
    required this.text,
    this.extra = '',
    this.isShared = false,
  });

  final String id;
  final String authorId;
  final String text;
  final String extra;
  final bool isShared;
}

abstract final class CustomKinds {
  static const fairPlay = 'fairplay';
  static const feeling = 'nvc.feeling';
  static const need = 'nvc.need';
  static const loveMap = 'lovemap';
  static const repair = 'repair';
  static const want = 'want';
}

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

  String get todayKey {
    final d = now;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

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

  // Today wants --------------------------------------------------------------
  static const todayWantsToolId = 'today.wants';

  Set<String> todayWants({required bool mine}) {
    final r = _latest(
      todayWantsToolId,
      (r) =>
          _mine(r.authorId) == mine &&
          r.data['payload'] is Map &&
          (r.data['payload'] as Map)['day'] == todayKey,
    );
    final items = (r?.data['payload'] as Map?)?['items'];
    return items is List
        ? {
            for (final i in items)
              if (i is String) i,
          }
        : {};
  }

  Future<void> saveTodayWants(Set<String> items) => _save(
    todayWantsToolId,
    'wants-$toolAuthor-$todayKey',
    {'day': todayKey, 'items': items.toList()..sort()},
  );

  // Custom items ----------------------------------------------------------
  /// Own items of [kind]; with [includePartner] also partner's shared ones.
  List<CustomItem> customItems(String kind, {bool includePartner = false}) {
    final result = <CustomItem>[];
    for (final r in toolRecords('custom.$kind')) {
      final p = r.data['payload'];
      if (p is! Map || p['text'] is! String) continue;
      final mine = _mine(r.authorId);
      if (!mine && !includePartner) continue;
      result.add(
        CustomItem(
          id: r.id,
          authorId: r.authorId,
          text: p['text'] as String,
          extra: p['extra'] is String ? p['extra'] as String : '',
          isShared: !r.isPrivate,
        ),
      );
    }
    result.sort((a, b) => a.text.toLowerCase().compareTo(b.text.toLowerCase()));
    return result;
  }

  Future<void> addCustomItem(
    String kind,
    String text, {
    String extra = '',
    bool shared = false,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _save(
      'custom.$kind',
      'custom-$kind-$toolAuthor-${now.microsecondsSinceEpoch}',
      {'text': clean, if (extra.trim().isNotEmpty) 'extra': extra.trim()},
      isPrivate: !shared,
    );
  }

  Future<void> deleteCustomItem(CustomItem item) async {
    if (!_mine(item.authorId)) return;
    await dependencies.repository.softDelete(
      entityType: SyncEntityTypes.toolEntry,
      id: item.id,
      authorId: toolAuthor,
      at: now.toUtc(),
    );
    await refresh();
  }

  // 18+ gate ---------------------------------------------------------------
  bool get adultConfirmed =>
      _latest(adultGateToolId, (r) => _mine(r.authorId)) != null;

  Future<void> confirmAdult() => _save(adultGateToolId, 'adult-$toolAuthor', {
    'confirmed': true,
  }, isPrivate: true);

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
