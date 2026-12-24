abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String loveMaps = '/love-maps';
  static const String dates = '/dates';
  static const String sync = '/sync';
  static const String gratitudes = '/gratitudes';
  static const String checkIn = '/check-in';
  static const String nvcTrainer = '/nvc';
  static const String sos = '/sos';
  static const String sosStart = '/sos/start';
  static const String notTherapy = '/sos/not-therapy';
  static const String dateIdeas = '/date-ideas';
  static const String tools = '/tools';
  static const String toolProfile = '/tools/profile';
  static const String toolLoveLanguages = '/tools/love-languages';
  static const String toolSpoons = '/tools/spoons';
  static const String toolNvcVocab = '/tools/nvc-vocab';
  static const String toolFairPlay = '/tools/fair-play';
  static const String toolMethods = '/tools/methods';

  /// Routes reachable from notification deep links
  /// (`coupleapp://open/<route>`), see BLUEPRINT_WAVE2 section 8.
  static const Map<String, String> deepLinkTargets = {
    'home': home,
    'check-in': checkIn,
    'nvc': nvcTrainer,
    'sos': sos,
    'date-ideas': dateIdeas,
    'dates': dates,
    'gratitudes': gratitudes,
    'love-maps': loveMaps,
    'sync': sync,
    'tools': tools,
    'spoons': toolSpoons,
  };

  /// Resolves a notification payload to a registered route; unknown or
  /// malformed payloads fall back to [home] instead of failing.
  static String routeForDeepLink(String? payload) {
    if (payload == null || payload.isEmpty) return home;
    final uri = Uri.tryParse(payload);
    if (uri == null) return home;
    if (uri.scheme == 'coupleapp' && uri.host == 'open') {
      final segment = uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;
      return deepLinkTargets[segment] ?? home;
    }
    if (payload.startsWith('/')) {
      return deepLinkTargets.values.contains(payload) ? payload : home;
    }
    return home;
  }
}
