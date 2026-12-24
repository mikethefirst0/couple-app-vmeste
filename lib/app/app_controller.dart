import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/dates/date_ideas.dart';
import '../core/dates/date_math.dart';
import '../core/motion/motion.dart';
import '../core/pairing/pairing_models.dart';
import '../core/preferences/app_preferences.dart';
import '../core/profile/profile_models.dart';
import '../core/reminders/local_reminder_scheduler.dart';
import '../core/rewards/growth_stage.dart';
import '../core/sos/sos_models.dart';
import '../core/thoughts/thought_of_day.dart';
import '../core/sync/sync_crypto.dart';
import '../core/sync/sync_models.dart';
import '../shared/widgets/growth_tree.dart';
import 'app_dependencies.dart';
import 'view_models.dart';

enum GratitudeFilter { all, mine, partner }

/// Single source of truth for Wave 1 screens: profile, pairing, sync and the
/// local-first data projection used to draw every screen.
class AppController extends ChangeNotifier {
  AppController({required this.dependencies});

  final AppDependencies dependencies;

  bool _initialized = false;
  String? _initializationError;
  UserProfile? _profile;
  AppPreferences _preferences = const AppPreferences();
  PairingSecret? _pairing;
  String? _pairingError;
  List<SyncRecord> _records = const [];
  int _warmthPoints = 0;
  List<PlannedReminder> _upcomingReminders = const [];
  List<PlannedReminder> _dueReminders = const [];
  final Set<String> _dismissedReminderKeys = <String>{};
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  DateTime get now => dependencies.now();

  /// All local records including private ones (read-only view).
  List<SyncRecord> get records => _records;

  bool get initialized => _initialized;
  String? get initializationError => _initializationError;
  UserProfile? get profile => _profile;
  AppPreferences get preferences => _preferences;
  PairingSecret? get pairing => _pairing;
  String? get pairingError => _pairingError;
  bool get isPaired => _pairing?.isPaired ?? false;

  /// Pair-wide seed for the deterministic thought of the day.
  int get thoughtSeed => thoughtSeedFromKey(_pairing?.keyBytes);
  bool get hasPairingSecret => _pairing != null;
  String? get partnerName => _pairing?.partnerDisplayName;
  String get partnerLabel =>
      partnerName?.trim().isNotEmpty == true ? partnerName!.trim() : 'Партнёр';
  String? get partnerMemberId => _pairing?.partnerMemberId;

  /// Stable member id of this device's author.
  String get memberId => _profile?.memberId ?? _pairing?.memberId ?? '';

  bool get isOnboardingComplete =>
      _profile?.onboardingComplete == true &&
      _profile?.disclaimerAccepted == true;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      _profile = await dependencies.profileStore.read();
      _preferences = await dependencies.preferencesStore.read();
      MotionHaptics.enabled = _preferences.hapticsEnabled;
      try {
        _pairing = await dependencies.pairingService.current();
      } on MissingSyncKeyException catch (error) {
        _pairing = null;
        _pairingError = error.message;
      } catch (_) {
        // A pairing fault must never block access to local-only data.
        _pairing = null;
        _pairingError = 'Не удалось прочитать данные сопряжения.';
      }
      await _refreshData();
      _refreshReminders();
    } catch (error) {
      _initializationError = error.toString();
    }
    _initialized = true;
    _notify();
  }

  Future<void> refresh() async {
    await _refreshData();
    _refreshReminders();
    _notify();
  }

  Future<void> _refreshData() async {
    final all = await dependencies.repository.allRecords(includePrivate: true);
    _records = List.unmodifiable(all);
    _warmthPoints = await dependencies.repository.warmthPoints();
  }

  void _refreshReminders() {
    final reminderDates = importantDates
        .map(
          (item) => ReminderDate(
            id: item.id,
            title: item.title,
            dateUtc: item.dateUtc,
            reminderDaysBefore: item.reminderDaysBefore,
          ),
        )
        .toList(growable: false);
    final current = now;
    final localNow = current.toLocal();
    final planned = dependencies.reminderScheduler.planUpcoming(
      dates: reminderDates,
      now: current,
    );
    _upcomingReminders = planned
        .where((reminder) => reminder.reminderAtLocal.isAfter(localNow))
        .toList(growable: false);
    _dueReminders = planned
        .where(
          (reminder) =>
              reminder.isDueAt(localNow) &&
              !_dismissedReminderKeys.contains(reminder.key),
        )
        .toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Onboarding
  // ---------------------------------------------------------------------------

  Future<void> completeOnboarding({
    required String name,
    required RelationshipStage stage,
    required bool acceptedDisclaimer,
  }) async {
    if (!acceptedDisclaimer) {
      throw StateError('Без понимания дисклеймера продолжить нельзя.');
    }
    if (!UserProfile.isValidName(name)) {
      throw ArgumentError('Введите имя (от 2 до 40 символов).');
    }
    final profile = UserProfile(
      memberId: _profile?.memberId ?? dependencies.uuid.v4(),
      name: name.trim(),
      stage: stage,
      onboardingComplete: true,
      disclaimerAccepted: true,
      disclaimerAcceptedAtUtc: now.toUtc(),
    );
    await dependencies.profileStore.write(profile);
    _profile = profile;
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Data projections
  // ---------------------------------------------------------------------------

  List<SyncRecord> get _liveRecords =>
      _records.where((record) => !record.isDeleted).toList(growable: false);

  List<GratitudeItem> get gratitudes {
    final items = _liveRecords
        .where((record) => record.entityType == SyncEntityTypes.gratitude)
        .map(GratitudeItem.fromRecord)
        .toList();
    items.sort((a, b) {
      final byDate = b.createdAtUtc.compareTo(a.createdAtUtc);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return items;
  }

  List<GratitudeItem> gratitudesFor(GratitudeFilter filter) {
    final mine = memberId;
    switch (filter) {
      case GratitudeFilter.all:
        return gratitudes;
      case GratitudeFilter.mine:
        return gratitudes
            .where((item) => item.authorId == mine)
            .toList(growable: false);
      case GratitudeFilter.partner:
        return gratitudes
            .where((item) => item.authorId != mine && !item.isPrivate)
            .toList(growable: false);
    }
  }

  bool isMine(String authorId) => isSameMember(authorId, memberId);

  List<LoveMapAnswerItem> get loveMapAnswers {
    final items = _liveRecords
        .where((record) => record.entityType == SyncEntityTypes.loveMap)
        .map(LoveMapAnswerItem.fromRecord)
        .toList();
    items.sort((a, b) => a.updatedAtUtc.compareTo(b.updatedAtUtc));
    return items;
  }

  LoveMapAnswerItem? latestLoveMapAnswer(
    String questionId, {
    required bool mine,
  }) {
    final ownId = memberId;
    LoveMapAnswerItem? latest;
    for (final answer in loveMapAnswers) {
      if (answer.questionId != questionId) continue;
      final belongsToMe = answer.authorId == ownId;
      if (belongsToMe != mine) continue;
      if (!mine && answer.record.isPrivate) continue;
      if (latest == null ||
          answer.updatedAtUtc.isAfter(latest.updatedAtUtc) ||
          (answer.updatedAtUtc == latest.updatedAtUtc &&
              answer.id.compareTo(latest.id) > 0)) {
        latest = answer;
      }
    }
    return latest;
  }

  List<BatteryLogItem> get batteryLogs {
    final items = _liveRecords
        .where((record) => record.entityType == SyncEntityTypes.battery)
        .map(BatteryLogItem.fromRecord)
        .toList();
    items.sort((a, b) {
      final byDate = b.loggedAtUtc.compareTo(a.loggedAtUtc);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return items;
  }

  BatteryLogItem? get ownBatteryToday {
    final today = DateMath.localDateOnly(now);
    for (final log in batteryLogs) {
      if (log.authorId != memberId) continue;
      if (DateMath.localDateOnly(log.loggedAtUtc.toLocal()) == today) {
        return log;
      }
    }
    return null;
  }

  /// Own battery level, defaulting to a neutral 50% before the first log today.
  int get ownBatteryLevel => ownBatteryToday?.level ?? 50;

  BatteryLogItem? get partnerLatestBattery {
    for (final log in batteryLogs) {
      if (log.authorId == memberId) continue;
      if (log.record.isPrivate) continue;
      return log;
    }
    return null;
  }

  List<ImportantDateItem> get importantDates {
    final items = _liveRecords
        .where((record) => record.entityType == SyncEntityTypes.importantDate)
        .map(ImportantDateItem.fromRecord)
        .toList();
    final nowLocal = now.toLocal();
    items.sort((a, b) {
      final aDays = daysUntilImportantDate(a, nowLocal);
      final bDays = daysUntilImportantDate(b, nowLocal);
      final byDays = aDays.compareTo(bDays);
      return byDays != 0 ? byDays : a.title.compareTo(b.title);
    });
    return items;
  }

  int daysUntilImportantDate(ImportantDateItem item, [DateTime? nowLocal]) {
    final parts = DateMath.calendarParts(item.dateUtc);
    return DateMath.daysUntil(
      month: parts.month,
      day: parts.day,
      nowLocal: nowLocal ?? now.toLocal(),
    );
  }

  ({ImportantDateItem date, int daysUntil})? get nearestImportantDate {
    final dates = importantDates;
    if (dates.isEmpty) return null;
    final nowLocal = now.toLocal();
    final nearest = dates.first;
    return (
      date: nearest,
      daysUntil: daysUntilImportantDate(nearest, nowLocal),
    );
  }

  List<PlannedReminder> get upcomingReminders =>
      List.unmodifiable(_upcomingReminders);
  List<PlannedReminder> get dueReminders => List.unmodifiable(_dueReminders);

  void dismissReminder(String key) {
    _dismissedReminderKeys.add(key);
    _refreshReminders();
    _notify();
  }

  int get warmthPoints => _warmthPoints;
  GrowthStage get growthStage => stageForWarmthPoints(_warmthPoints);
  int? get nextWarmthGoal => nextWarmthThreshold(_warmthPoints);

  // ---------------------------------------------------------------------------
  // Gratitudes
  // ---------------------------------------------------------------------------

  Future<void> addGratitude(String text, {bool isPrivate = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Напишите пару слов благодарности.');
    }
    if (trimmed.length > 280) {
      throw ArgumentError('Слишком длинная запись (максимум 280 символов).');
    }
    _requireMember();
    await dependencies.repository.createGratitude(
      authorId: memberId,
      text: trimmed,
      visibility: isPrivate
          ? RecordVisibility.private
          : RecordVisibility.shared,
      at: now.toUtc(),
    );
    await _refreshData();
    _refreshReminders();
    _notify();
  }

  Future<void> setGratitudeReaction(String id, String? reaction) async {
    final record = await dependencies.repository.find(
      SyncEntityTypes.gratitude,
      id,
    );
    if (record == null || record.isDeleted) return;
    final data = Map<String, Object?>.from(record.data);
    final trimmed = reaction?.trim();
    data['reaction'] = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    await dependencies.repository.write(
      record.copyWith(
        updatedAtUtc: _stampAfter(record),
        data: Map.unmodifiable(data),
      ),
    );
    await _refreshData();
    _notify();
  }

  Future<void> deleteGratitude(String id) async {
    final record = await dependencies.repository.find(
      SyncEntityTypes.gratitude,
      id,
    );
    if (record == null || record.isDeleted) return;
    _requireMember();
    await dependencies.repository.softDelete(
      entityType: SyncEntityTypes.gratitude,
      id: id,
      authorId: memberId,
      at: _stampAfter(record),
    );
    await _refreshData();
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Love maps
  // ---------------------------------------------------------------------------

  Future<void> saveLoveMapAnswer(String questionId, String answer) async {
    final trimmed = answer.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Ответ не может быть пустым.');
    }
    if (trimmed.length > 300) {
      throw ArgumentError('Слишком длинный ответ (максимум 300 символов).');
    }
    _requireMember();
    final existing = latestLoveMapAnswer(questionId, mine: true)?.record;
    if (existing != null) {
      final data = Map<String, Object?>.from(existing.data);
      data['answer'] = trimmed;
      await dependencies.repository.write(
        existing.copyWith(
          updatedAtUtc: _stampAfter(existing),
          data: Map.unmodifiable(data),
        ),
      );
    } else {
      await dependencies.repository.createLoveMapAnswer(
        authorId: memberId,
        questionId: questionId,
        answer: trimmed,
        at: now.toUtc(),
      );
    }
    await _refreshData();
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Battery of the day
  // ---------------------------------------------------------------------------

  Future<void> saveBatteryLevel(int level) async {
    final clamped = level.clamp(0, 100);
    _requireMember();
    final today = DateMath.localDateOnly(now);
    BatteryLogItem? existing;
    for (final log in batteryLogs) {
      if (log.authorId != memberId) continue;
      if (DateMath.localDateOnly(log.loggedAtUtc.toLocal()) == today) {
        existing = log;
        break;
      }
    }
    if (existing != null) {
      final data = Map<String, Object?>.from(existing.record.data);
      data['level'] = clamped;
      await dependencies.repository.write(
        existing.record.copyWith(
          updatedAtUtc: _stampAfter(existing.record),
          data: Map.unmodifiable(data),
        ),
      );
    } else {
      await dependencies.repository.createBatteryLog(
        authorId: memberId,
        level: clamped,
        at: now.toUtc(),
      );
    }
    await _refreshData();
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Daily check-ins (BLUEPRINT_WAVE2 section 3)
  // ---------------------------------------------------------------------------

  /// Local calendar day key (`yyyy-MM-dd`) for today's check-in.
  String get todayDayKey => DateMath.localDayKey(now);

  List<CheckInItem> get checkIns {
    final items = _liveRecords
        .where((record) => record.entityType == SyncEntityTypes.checkIn)
        .map(CheckInItem.fromRecord)
        .toList();
    items.sort((a, b) {
      final byDay = b.day.compareTo(a.day);
      if (byDay != 0) return byDay;
      final byUpdated = b.updatedAtUtc.compareTo(a.updatedAtUtc);
      return byUpdated != 0 ? byUpdated : b.id.compareTo(a.id);
    });
    return items;
  }

  CheckInItem? get ownCheckInToday {
    final day = todayDayKey;
    CheckInItem? latest;
    for (final item in checkIns) {
      if (item.day != day) continue;
      if (!isMine(item.authorId)) continue;
      if (latest == null || _isNewerCheckIn(item, latest)) latest = item;
    }
    return latest;
  }

  /// Partner's check-in for today, exposed only after it was explicitly shared.
  CheckInItem? get partnerCheckInToday {
    if (memberId.isEmpty) return null;
    final day = todayDayKey;
    CheckInItem? latest;
    for (final item in checkIns) {
      if (item.day != day) continue;
      if (isMine(item.authorId)) continue;
      if (!item.isShared) continue;
      if (latest == null || _isNewerCheckIn(item, latest)) latest = item;
    }
    return latest;
  }

  bool _isNewerCheckIn(CheckInItem candidate, CheckInItem current) {
    final byUpdated = candidate.updatedAtUtc.compareTo(current.updatedAtUtc);
    return byUpdated != 0
        ? byUpdated > 0
        : candidate.id.compareTo(current.id) > 0;
  }

  /// Saves (or edits) the single check-in for today.
  ///
  /// Mood and note remain private until [shareWithPartner] is true. Turning
  /// sharing off makes the row private again and removes `sharedAtUtc`.
  Future<void> saveCheckIn({
    required int moodScore,
    required int energyScore,
    String? note,
    required bool shareWithPartner,
  }) async {
    if (moodScore < 1 || moodScore > 5) {
      throw ArgumentError('Настроение должно быть от 1 до 5.');
    }
    if (energyScore < 1 || energyScore > 5) {
      throw ArgumentError('Энергия должна быть от 1 до 5.');
    }
    final trimmedNote = note?.trim() ?? '';
    if (trimmedNote.length > 280) {
      throw ArgumentError('Слишком длинная заметка (максимум 280 символов).');
    }
    _requireMember();
    final day = todayDayKey;
    final nowUtc = now.toUtc();
    final existing = await dependencies.repository.findCheckInForDay(
      authorDeviceId: memberId,
      day: day,
    );
    final existingSharedAt = existing == null
        ? null
        : _parseCheckInDate(existing.data['sharedAtUtc']);
    await dependencies.repository.saveCheckIn(
      authorDeviceId: memberId,
      day: day,
      moodScore: moodScore,
      energyScore: energyScore,
      note: trimmedNote.isEmpty ? null : trimmedNote,
      sharedAtUtc: shareWithPartner ? (existingSharedAt ?? nowUtc) : null,
      clearSharedAt: !shareWithPartner,
      at: nowUtc,
    );
    await _refreshData();
    _notify();
  }

  DateTime? _parseCheckInDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value)?.toUtc();
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Nonviolent communication trainer (BLUEPRINT_WAVE2 section 4)
  // ---------------------------------------------------------------------------

  static const int _maxNvcTextLength = 2000;

  List<NvcDraftItem> get nvcDrafts {
    final items = _liveRecords
        .where((record) => record.entityType == SyncEntityTypes.nvcDraft)
        .map(NvcDraftItem.fromRecord)
        .toList();
    items.sort((a, b) {
      final byUpdated = b.updatedAtUtc.compareTo(a.updatedAtUtc);
      return byUpdated != 0 ? byUpdated : b.id.compareTo(a.id);
    });
    return items;
  }

  /// Own drafts, including sent copies kept at the author's device.
  List<NvcDraftItem> get ownNvcDrafts {
    final mine = memberId;
    if (mine.isEmpty) return const [];
    return nvcDrafts
        .where((item) => item.authorId == mine)
        .toList(growable: false);
  }

  /// Latest unsent private draft, restored when reopening the trainer.
  NvcDraftItem? get activeNvcDraft {
    for (final item in ownNvcDrafts) {
      if (!item.isSent) return item;
    }
    return null;
  }

  List<NvcDraftItem> get sentNvcDrafts {
    final items = ownNvcDrafts.where((item) => item.isSent).toList();
    items.sort((a, b) {
      final bySent = (b.sentAtUtc ?? b.updatedAtUtc).compareTo(
        a.sentAtUtc ?? a.updatedAtUtc,
      );
      return bySent != 0 ? bySent : b.id.compareTo(a.id);
    });
    return items;
  }

  /// Shared NVC messages authored by the partner; shown read-only.
  List<NvcDraftItem> get partnerNvcDrafts {
    final mine = memberId;
    if (mine.isEmpty) return const [];
    final items = nvcDrafts
        .where(
          (item) => item.authorId != mine && item.isSent && !item.isPrivate,
        )
        .toList();
    items.sort((a, b) {
      final bySent = (b.sentAtUtc ?? b.updatedAtUtc).compareTo(
        a.sentAtUtc ?? a.updatedAtUtc,
      );
      return bySent != 0 ? bySent : b.id.compareTo(a.id);
    });
    return items;
  }

  /// Saves or updates the private NVC draft and returns its id.
  ///
  /// The draft stays private (`isPrivate = true`, no `sentAtUtc`) until the
  /// explicit [sendNvcDraft] call.
  Future<String> saveNvcDraft({
    String? id,
    required String observation,
    required String feeling,
    required String need,
    required String request,
    required int step,
  }) async {
    if (step < 0 || step > 3) {
      throw ArgumentError('Шаг должен быть от 0 до 3.');
    }
    final fields = [observation, feeling, need, request];
    for (final field in fields) {
      if (field.length > _maxNvcTextLength) {
        throw ArgumentError(
          'Слишком длинный текст (максимум $_maxNvcTextLength символов).',
        );
      }
    }
    _requireMember();
    if (id != null) {
      final existing = await dependencies.repository.find(
        SyncEntityTypes.nvcDraft,
        id,
      );
      if (existing != null && existing.isDeleted) {
        id = null;
      } else if (existing != null && existing.authorId != memberId) {
        throw StateError('Нельзя изменить чужой черновик.');
      } else if (existing != null &&
          _optionalDate(existing.data['sentAtUtc']) != null) {
        throw StateError('Отправленное сообщение нельзя изменить.');
      }
    }
    final saved = await dependencies.repository.saveNvcDraft(
      authorDeviceId: memberId,
      observation: observation.trim(),
      feeling: feeling.trim(),
      need: need.trim(),
      request: request.trim(),
      step: step,
      id: id,
      at: now.toUtc(),
    );
    await _refreshData();
    _notify();
    return saved.id;
  }

  /// Explicitly sends a saved draft to the partner.
  ///
  /// Sets `sentAtUtc` and makes the record shared/exportable; the author keeps
  /// a copy and the partner receives a read-only copy via the pair package.
  Future<void> sendNvcDraft(String id) async {
    _requireMember();
    final existing = await dependencies.repository.find(
      SyncEntityTypes.nvcDraft,
      id,
    );
    if (existing == null || existing.isDeleted) {
      throw ArgumentError('Черновик не найден.');
    }
    if (existing.authorId != memberId) {
      throw StateError('Нельзя отправить чужой черновик.');
    }
    if (_optionalDate(existing.data['sentAtUtc']) != null) return;
    final fields = ['observation', 'feeling', 'need', 'request'];
    for (final key in fields) {
      final value = existing.data[key];
      if (value is! String || value.trim().isEmpty) {
        throw ArgumentError(
          'Заполните все четыре шага — так партнёру будет понятнее.',
        );
      }
    }
    await dependencies.repository.sendNvcDraft(id, at: now.toUtc());
    await _refreshData();
    _notify();
  }

  DateTime? _optionalDate(Object? value) {
    if (value is DateTime) return value.toUtc();
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value)?.toUtc();
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Date ideas: private swipes, HMAC matching (BLUEPRINT_WAVE2 section 6)
  // ---------------------------------------------------------------------------

  /// Latest own verdict per idea id. Never exported.
  Map<String, String> get dateSwipeVerdicts {
    final mine = memberId.isEmpty ? 'local' : memberId;
    final latest = <String, SyncRecord>{};
    for (final record in _records) {
      if (record.entityType != SyncEntityTypes.dateSwipe) continue;
      if (record.isDeleted || record.authorId != mine) continue;
      final ideaId = record.data['ideaId'];
      if (ideaId is! String) continue;
      final previous = latest[ideaId];
      if (previous == null ||
          record.updatedAtUtc.isAfter(previous.updatedAtUtc)) {
        latest[ideaId] = record;
      }
    }
    return {
      for (final entry in latest.entries)
        entry.key: entry.value.data['verdict'] as String? ?? swipeSkip,
    };
  }

  /// Stores a private swipe. One record per idea: re-swiping updates it.
  Future<void> recordDateSwipe(String ideaId, {required bool liked}) async {
    final author = memberId.isEmpty ? 'local' : memberId;
    await dependencies.repository.createDateSwipe(
      id: 'swipe-$author-$ideaId',
      authorDeviceId: author,
      ideaId: ideaId,
      verdict: liked ? swipeLike : swipeSkip,
      at: now.toUtc(),
    );
    await _refreshData();
    _notify();
  }

  /// Forgets own skips so the deck can be reviewed again; likes stay.
  Future<void> resetDateSkips() async {
    final author = memberId.isEmpty ? 'local' : memberId;
    for (final entry in dateSwipeVerdicts.entries) {
      if (entry.value != swipeSkip) continue;
      await dependencies.repository.softDelete(
        entityType: SyncEntityTypes.dateSwipe,
        id: 'swipe-$author-${entry.key}',
        authorId: author,
        at: now.toUtc(),
      );
    }
    await _refreshData();
    _notify();
  }

  /// Mutual likes, one per idea, newest first.
  List<DateMatchItem> get dateMatches {
    final byIdea = <String, DateMatchItem>{};
    for (final record in _records) {
      if (record.entityType != SyncEntityTypes.dateMatch) continue;
      if (record.isDeleted) continue;
      final ideaId = record.data['ideaId'];
      if (ideaId is! String) continue;
      final item = DateMatchItem(
        id: record.id,
        ideaId: ideaId,
        matchedAtUtc:
            _optionalDate(record.data['matchedAtUtc']) ?? record.updatedAtUtc,
      );
      final previous = byIdea[ideaId];
      if (previous == null || item.id.compareTo(previous.id) < 0) {
        byIdea[ideaId] = item;
      }
    }
    final items = byIdea.values.toList()
      ..sort((a, b) => b.matchedAtUtc.compareTo(a.matchedAtUtc));
    return items;
  }

  /// Title used when a matched idea is planned as an important date.
  static String plannedDateTitle(String ideaTitle) => 'Свидание: $ideaTitle';

  bool isDateIdeaPlanned(String ideaTitle) {
    final title = plannedDateTitle(ideaTitle);
    return importantDates.any((item) => item.title == title);
  }

  /// "Запланировать": creates a Wave 1 important date.
  Future<void> scheduleDateIdea({
    required String ideaTitle,
    required DateTime localDate,
  }) {
    return saveImportantDate(
      title: plannedDateTitle(ideaTitle),
      localDate: localDate,
      reminderDaysBefore: 1,
    );
  }

  // ---------------------------------------------------------------------------
  // SOS pause (local only, never synced)
  // ---------------------------------------------------------------------------

  /// All local SOS sessions, newest first.
  List<SosSessionItem> get sosSessions {
    final items = <SosSessionItem>[];
    for (final record in _records) {
      if (record.entityType != SyncEntityTypes.sosSession) continue;
      if (record.isDeleted) continue;
      final ends = _optionalDate(record.data['endsAtUtc']);
      if (ends == null) continue;
      items.add(
        SosSessionItem(
          id: record.id,
          startedAtUtc:
              _optionalDate(record.data['startedAtUtc']) ?? record.updatedAtUtc,
          endsAtUtc: ends,
          completedAtUtc: _optionalDate(record.data['completedAtUtc']),
        ),
      );
    }
    items.sort((a, b) => b.startedAtUtc.compareTo(a.startedAtUtc));
    return items;
  }

  /// The running pause restored from `endsAtUtc`, if any.
  SosSessionItem? get activeSosSession {
    final current = now;
    for (final item in sosSessions) {
      if (item.isActiveAt(current)) return item;
    }
    return null;
  }

  bool get isSosActive => activeSosSession != null;

  String get _sosAuthor => memberId.isEmpty ? 'local' : memberId;

  /// Starts (or resumes) a 20-minute pause. Idempotent while one is running.
  Future<SosSessionItem> startSosSession() async {
    final existing = activeSosSession;
    if (existing != null) return existing;
    final startedAt = now.toUtc();
    final record = await dependencies.repository.createSosSession(
      authorDeviceId: _sosAuthor,
      startedAtUtc: startedAt,
      endsAtUtc: startedAt.add(sosPauseDuration),
      at: startedAt,
    );
    await _refreshData();
    _notify();
    return sosSessions.firstWhere((item) => item.id == record.id);
  }

  /// Ends the pause softly; no outcome is evaluated or stored.
  Future<void> completeSosSession(String id) async {
    SosSessionItem? item;
    for (final candidate in sosSessions) {
      if (candidate.id == id) item = candidate;
    }
    if (item == null || item.isCompleted) return;
    final at = now.toUtc();
    await dependencies.repository.createSosSession(
      id: item.id,
      authorDeviceId: _sosAuthor,
      startedAtUtc: item.startedAtUtc,
      endsAtUtc: item.endsAtUtc,
      completedAtUtc: at,
      at: at,
    );
    await _refreshData();
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Important dates and local reminders
  // ---------------------------------------------------------------------------

  Future<void> saveImportantDate({
    String? id,
    required String title,
    required DateTime localDate,
    required int reminderDaysBefore,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Введите название даты.');
    }
    if (trimmed.length > 60) {
      throw ArgumentError('Название слишком длинное (максимум 60 символов).');
    }
    _requireMember();
    final storedDate = DateMath.storeCalendarDate(localDate);
    final existing = id == null
        ? null
        : await dependencies.repository.find(SyncEntityTypes.importantDate, id);
    if (existing != null && !existing.isDeleted) {
      final data = Map<String, Object?>.from(existing.data);
      data['title'] = trimmed;
      data['dateUtc'] = storedDate.toIso8601String();
      data['reminderDaysBefore'] = reminderDaysBefore;
      await dependencies.repository.write(
        existing.copyWith(
          updatedAtUtc: _stampAfter(existing),
          data: Map.unmodifiable(data),
        ),
      );
    } else {
      await dependencies.repository.createImportantDate(
        authorId: memberId,
        title: trimmed,
        dateUtc: storedDate,
        reminderDaysBefore: reminderDaysBefore,
        at: now.toUtc(),
      );
    }
    _dismissedReminderKeys.clear();
    await _refreshData();
    _refreshReminders();
    _notify();
  }

  Future<void> deleteImportantDate(String id) async {
    final existing = await dependencies.repository.find(
      SyncEntityTypes.importantDate,
      id,
    );
    if (existing == null || existing.isDeleted) return;
    _requireMember();
    await dependencies.repository.softDelete(
      entityType: SyncEntityTypes.importantDate,
      id: id,
      authorId: memberId,
      at: _stampAfter(existing),
    );
    _dismissedReminderKeys.clear();
    await _refreshData();
    _refreshReminders();
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Pairing and sync
  // ---------------------------------------------------------------------------

  PairingPayload? get pendingInvitation => invitationPayloadOf(_pairing);

  Future<PairingPayload> createPairingInvitation() async {
    final payload = await dependencies.pairingService.createInvitation(
      displayName: _profile?.name,
      memberId: _profile?.memberId,
    );
    _pairing = await dependencies.pairingService.current();
    _pairingError = null;
    _notify();
    return payload;
  }

  Future<void> acceptPairingCode(String code) async {
    try {
      _pairing = await dependencies.pairingService.acceptInvitation(
        code,
        displayName: _profile?.name,
        memberId: _profile?.memberId,
      );
      _pairingError = null;
      _notify();
    } on InvalidPairingCodeException catch (error) {
      _pairingError = error.message;
      _notify();
      rethrow;
    }
  }

  Future<void> unpair() async {
    await dependencies.pairingService.unpair();
    _pairing = null;
    _pairingError = null;
    _notify();
  }

  Future<Uint8List> exportEncryptedPackage() {
    return dependencies.syncService.exportEncryptedPackage();
  }

  Future<void> shareEncryptedPackage({Rect? sharePositionOrigin}) {
    return dependencies.shareChannel.share(
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<ImportReport> importEncryptedPackageBytes(Uint8List bytes) async {
    final report = await dependencies.syncService.importEncryptedPackage(bytes);
    _pairing = await dependencies.pairingService.current();
    await _refreshData();
    _refreshReminders();
    _notify();
    return report;
  }

  Future<ImportReport> importPackageText(String rawText) async {
    return importEncryptedPackageBytes(decodePackageText(rawText));
  }

  static Uint8List decodePackageText(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const InvalidSyncPackageException('Вставьте зашифрованный пакет.');
    }
    if (trimmed.startsWith('{')) {
      return Uint8List.fromList(utf8.encode(trimmed));
    }
    final compact = trimmed.replaceAll(RegExp(r'\s+'), '');
    try {
      return Uint8List.fromList(base64Decode(compact));
    } on FormatException {
      try {
        return Uint8List.fromList(
          base64Url.decode(base64Url.normalize(compact)),
        );
      } on FormatException {
        throw const InvalidSyncPackageException(
          'Пакет должен быть JSON или base64.',
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Personal backup
  // ---------------------------------------------------------------------------

  Future<String> createPersonalBackup(String password) {
    return dependencies.personalBackup.createBackup(password);
  }

  Future<ImportReport> restorePersonalBackup(
    String backup,
    String password,
  ) async {
    final report = await dependencies.personalBackup.restoreBackup(
      backup,
      password,
    );
    await _refreshData();
    _refreshReminders();
    _notify();
    return report;
  }

  // ---------------------------------------------------------------------------
  // Preferences
  // ---------------------------------------------------------------------------

  Future<void> setThemeMode(ThemeMode mode) async {
    _preferences = _preferences.copyWith(themeMode: mode);
    await dependencies.preferencesStore.write(_preferences);
    _notify();
  }

  Future<void> setAnimationsEnabled(bool enabled) async {
    _preferences = _preferences.copyWith(animationsEnabled: enabled);
    await dependencies.preferencesStore.write(_preferences);
    _notify();
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    _preferences = _preferences.copyWith(hapticsEnabled: enabled);
    MotionHaptics.enabled = enabled;
    await dependencies.preferencesStore.write(_preferences);
    _notify();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _requireMember() {
    if (memberId.isEmpty) {
      throw StateError('Профиль ещё не создан.');
    }
  }

  DateTime _stampAfter(SyncRecord existing) {
    final stamp = now.toUtc();
    final previous = existing.updatedAtUtc.toUtc();
    if (stamp.isAfter(previous)) return stamp;
    return previous.add(const Duration(microseconds: 1));
  }
}
