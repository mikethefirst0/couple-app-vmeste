import 'dart:convert';
import 'dart:math' as math;

/// SOS pause length (BLUEPRINT_WAVE2 section 5).
const Duration sosPauseDuration = Duration(minutes: 20);

/// Breathing cycle: inhale 4 s, exhale 6 s.
const Duration sosInhaleDuration = Duration(seconds: 4);
const Duration sosExhaleDuration = Duration(seconds: 6);
Duration get sosBreathCycle => sosInhaleDuration + sosExhaleDuration;

enum SosBreathPhase {
  inhale('Вдох', 4),
  exhale('Выдох', 6);

  const SosBreathPhase(this.label, this.seconds);

  final String label;
  final int seconds;
}

/// Snapshot of the breathing cycle derived from wall-clock time, never ticks.
class SosBreathState {
  const SosBreathState({
    required this.phase,
    required this.phaseProgress,
    required this.secondsLeftInPhase,
  });

  /// Computes the phase for [elapsed] time since the session start.
  factory SosBreathState.at(Duration elapsed) {
    final cycleMs = sosBreathCycle.inMilliseconds;
    final inhaleMs = sosInhaleDuration.inMilliseconds;
    var ms = elapsed.inMilliseconds % cycleMs;
    if (ms < 0) ms += cycleMs;
    if (ms < inhaleMs) {
      return SosBreathState(
        phase: SosBreathPhase.inhale,
        phaseProgress: ms / inhaleMs,
        secondsLeftInPhase: ((inhaleMs - ms) / 1000).ceil(),
      );
    }
    final exhaleMs = cycleMs - inhaleMs;
    final into = ms - inhaleMs;
    return SosBreathState(
      phase: SosBreathPhase.exhale,
      phaseProgress: into / exhaleMs,
      secondsLeftInPhase: ((exhaleMs - into) / 1000).ceil(),
    );
  }

  final SosBreathPhase phase;
  final double phaseProgress;
  final int secondsLeftInPhase;

  /// Circle scale 0..1: rises during inhale, falls during exhale (sine ease).
  double get expansion {
    // Half-cosine gives a smooth sinusoidal radius without jerks.
    final eased = 0.5 - 0.5 * math.cos(phaseProgress * math.pi);
    return phase == SosBreathPhase.inhale ? eased : 1 - eased;
  }
}

/// Local-only SOS session view model.
class SosSessionItem {
  const SosSessionItem({
    required this.id,
    required this.startedAtUtc,
    required this.endsAtUtc,
    this.completedAtUtc,
  });

  final String id;
  final DateTime startedAtUtc;
  final DateTime endsAtUtc;
  final DateTime? completedAtUtc;

  bool get isCompleted => completedAtUtc != null;

  /// Remaining time from the persisted end timestamp; clamps at zero.
  Duration remainingAt(DateTime now) {
    final left = endsAtUtc.difference(now.toUtc());
    return left.isNegative ? Duration.zero : left;
  }

  Duration elapsedAt(DateTime now) {
    final elapsed = now.toUtc().difference(startedAtUtc);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  bool isActiveAt(DateTime now) =>
      !isCompleted && remainingAt(now) > Duration.zero;
}

String formatSosRemaining(Duration remaining) {
  final total = (remaining.inMilliseconds / 1000).ceil();
  final minutes = total ~/ 60;
  final seconds = total % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Gottman-style repair attempts (BLUEPRINT_WAVE2 section 5, minimum 12).
const List<String> sosRepairPhrases = [
  'Давай начнём сначала.',
  'Мне важно, что ты чувствуешь.',
  'Я не хочу ссориться, я хочу понять.',
  'Мне нужна минута, чтобы успокоиться.',
  'Я слышу тебя. Расскажи ещё.',
  'Кажется, я сказал(а) резко. Прости.',
  'Мы в одной команде.',
  'Давай сделаем паузу и вернёмся к этому.',
  'Что тебе сейчас нужно от меня?',
  'Я люблю тебя, даже когда мы спорим.',
  'Помоги мне понять, как ты это видишь.',
  'Ты прав(а) в том, что…',
  'Можно я попробую сказать это мягче?',
  'Давай поищем решение вместе.',
];

const String sosPartnerMessage = 'Мне нужна пауза на 20 минут, я вернусь.';

const String todoOwnerVerify = 'TODO_OWNER_VERIFY';

/// Offline help contact from `assets/help/contacts.json`.
class HelpContact {
  const HelpContact({
    required this.region,
    required this.name,
    required this.phone,
    required this.hours,
    required this.verifiedAt,
  });

  factory HelpContact.fromJson(Map<String, Object?> json) {
    String field(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Поле "$key" контакта помощи пустое.');
      }
      return value.trim();
    }

    return HelpContact(
      region: field('region'),
      name: field('name'),
      phone: field('phone'),
      hours: field('hours'),
      verifiedAt: field('verifiedAt'),
    );
  }

  final String region;
  final String name;
  final String phone;
  final String hours;
  final String verifiedAt;

  /// Only owner-verified numbers are shown; placeholders stay hidden.
  bool get isVerified =>
      !phone.contains(todoOwnerVerify) &&
      !verifiedAt.contains(todoOwnerVerify) &&
      DateTime.tryParse(verifiedAt) != null;

  static List<HelpContact> parseList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.isEmpty) {
      throw const FormatException('Список контактов помощи пуст.');
    }
    return [
      for (final item in decoded)
        if (item is Map<String, Object?>)
          HelpContact.fromJson(item)
        else
          throw const FormatException('Неверная запись контакта.'),
    ];
  }
}
