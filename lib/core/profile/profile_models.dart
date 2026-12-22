enum RelationshipStage {
  dating('Встречаемся'),
  married('В браке'),
  ldr('На расстоянии');

  const RelationshipStage(this.label);

  final String label;

  static RelationshipStage fromName(String? name) {
    return RelationshipStage.values.firstWhere(
      (stage) => stage.name == name,
      orElse: () => RelationshipStage.dating,
    );
  }
}

/// Local-only profile collected during consent-first onboarding.
class UserProfile {
  const UserProfile({
    required this.memberId,
    required this.name,
    required this.stage,
    required this.onboardingComplete,
    required this.disclaimerAccepted,
    this.disclaimerAcceptedAtUtc,
  });

  final String memberId;
  final String name;
  final RelationshipStage stage;
  final bool onboardingComplete;
  final bool disclaimerAccepted;
  final DateTime? disclaimerAcceptedAtUtc;

  Map<String, Object?> toJson() {
    return {
      'v': 1,
      'memberId': memberId,
      'name': name,
      'stage': stage.name,
      'onboardingComplete': onboardingComplete,
      'disclaimerAccepted': disclaimerAccepted,
      'disclaimerAcceptedAtUtc': disclaimerAcceptedAtUtc
          ?.toUtc()
          .toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, Object?> json) {
    final memberId = json['memberId'];
    final name = json['name'];
    if (memberId is! String || memberId.isEmpty) {
      throw const FormatException('Invalid profile memberId');
    }
    if (name is! String || name.isEmpty) {
      throw const FormatException('Invalid profile name');
    }
    final acceptedRaw = json['disclaimerAcceptedAtUtc'];
    if (acceptedRaw != null && acceptedRaw is! String) {
      throw const FormatException('Invalid profile disclaimer timestamp');
    }
    final acceptedAt = acceptedRaw is String
        ? DateTime.tryParse(acceptedRaw)?.toUtc()
        : null;
    final stageRaw = json['stage'];
    if (stageRaw != null && stageRaw is! String) {
      throw const FormatException('Invalid profile stage');
    }
    return UserProfile(
      memberId: memberId,
      name: name,
      stage: RelationshipStage.fromName(stageRaw as String?),
      onboardingComplete: json['onboardingComplete'] == true,
      disclaimerAccepted: json['disclaimerAccepted'] == true,
      disclaimerAcceptedAtUtc: acceptedAt,
    );
  }

  static bool isValidName(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= 2 && trimmed.length <= 40;
  }
}
