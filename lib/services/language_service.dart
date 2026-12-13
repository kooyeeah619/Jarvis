import 'settings_service.dart';

/// Central language-directive helpers for universal multilingual support.
///
/// The configured AI model performs language understanding and generation.
/// This service does not keep a list of supported languages: it only reads the
/// optional user preference from [SettingsService] (single source of truth) and
/// builds prompt directives.
class LanguageService {
  LanguageService._();

  /// Active language preference: 'auto' (default) or an optional explicit
  /// language name / BCP-47 code chosen by the user.
  static String get preference => SettingsService.instance.conversationLanguage;

  /// Whether an explicit language override is configured.
  static bool get hasExplicitOverride {
    final value = preference.trim();
    return value.isNotEmpty && value.toLowerCase() != 'auto';
  }

  /// Language directive injected into conversational AI system prompts.
  ///
  /// In auto mode (the default) the model itself must detect and mirror the
  /// language of the latest user message, so no language list is consulted.
  /// [latestUserText] is accepted for future context-aware hints but is not
  /// classified locally.
  static String responseLanguageDirective([String? latestUserText]) {
    if (hasExplicitOverride) {
      return 'LANGUAGE OVERRIDE: Reply in "${preference.trim()}" '
          '(interpreted as a language name or BCP-47 code) regardless of the '
          'language the user writes in. $_preserveRules';
    }
    return _autoDirective;
  }

  static const String _preserveRules =
      'Never translate app names, model names, file paths, URLs, code, '
      'shell commands, JSON keys, or required machine-readable output. '
      'Keep technical terms in the original form when that is clearer.';

  static const String _autoDirective =
      'LANGUAGE: Automatically match the language of the user\'s latest '
      'message. English input -> English reply; Filipino input -> Filipino '
      'reply; Taglish input -> natural Taglish reply; Japanese -> Japanese; '
      'Spanish -> Spanish; and likewise for ANY other language the configured '
      'model can produce. Never ask the user to choose a language. If the '
      'model cannot produce that language, reply in English and say so '
      'briefly. $_preserveRules';
}
