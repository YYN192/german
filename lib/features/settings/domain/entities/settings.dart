import 'package:equatable/equatable.dart';

/// How forgiving typed-answer grading is (§4.6).
enum TypingStrictness {
  /// Transliterations (ae/oe/ue/ss) and typos count as wrong.
  strict,

  /// One-letter typos on longer words and transliterations are "almost".
  normal,

  /// Also allows two-letter typos on words of 8+ characters.
  lenient,
}

enum AppThemeMode { system, light, dark }

/// Where German audio comes from.
enum SpeechSource {
  /// The phone's own text-to-speech engine (default).
  phone,

  /// Clips bundled with the app ("Stufe voices"); text without a clip
  /// (own cards) still uses the phone's engine.
  bundled,
}

/// Every learner setting (§3.6), with the brief's defaults.
final class Settings extends Equatable {
  const Settings({
    this.newItemsPerDay = 10,
    this.maxReviewsPerSession = 150,
    this.desiredRetention = 0.90,
    this.voiceName,
    this.voiceLocale,
    this.speechSource = SpeechSource.phone,
    this.normalRate = 0.5,
    this.slowRate = 0.35,
    this.autoPlay = true,
    this.answerSounds = true,
    this.varyVoices = true,
    this.speakingEnabled = true,
    this.typingStrictness = TypingStrictness.normal,
    this.genderColours = true,
    this.reminderEnabled = false,
    this.reminderMinutes = 19 * 60,
    this.themeMode = AppThemeMode.system,
    this.ttsBannerDismissed = false,
    this.onlyOneVoiceNoticeShown = false,
    this.weeklyTarget = 5,
    this.reminderOfferShown = false,
  });

  static const newItemsRange = (min: 0, max: 30);
  static const retentionRange = (min: 0.80, max: 0.95);

  final int newItemsPerDay;
  final int maxReviewsPerSession;
  final double desiredRetention;

  /// Chosen German TTS voice (null = engine default).
  final String? voiceName;
  final String? voiceLocale;

  /// Phone voice or the bundled "Stufe voices".
  final SpeechSource speechSource;
  final double normalRate;
  final double slowRate;

  /// Play audio when an answer is revealed.
  final bool autoPlay;

  /// Short sounds with each verdict and at the end of a session.
  final bool answerSounds;

  /// Rotate German voices in listening drills (§7).
  final bool varyVoices;

  /// Optional "Say it" steps (E12).
  final bool speakingEnabled;
  final TypingStrictness typingStrictness;
  final bool genderColours;
  final bool reminderEnabled;

  /// Local time of the daily reminder, minutes after midnight.
  final int reminderMinutes;
  final AppThemeMode themeMode;
  final bool ttsBannerDismissed;
  final bool onlyOneVoiceNoticeShown;

  /// Days a week the learner wants to practise (R10 Variant W): Today
  /// shows the week against it. Nothing happens when it is missed.
  final int weeklyTarget;

  /// Today offered the daily reminder once (after the first finished day).
  final bool reminderOfferShown;

  /// Settings → Days a week.
  static const weeklyTargetRange = (min: 3, max: 7);

  Settings copyWith({
    int? newItemsPerDay,
    int? maxReviewsPerSession,
    double? desiredRetention,
    String? Function()? voiceName,
    String? Function()? voiceLocale,
    SpeechSource? speechSource,
    double? normalRate,
    double? slowRate,
    bool? autoPlay,
    bool? answerSounds,
    bool? varyVoices,
    bool? speakingEnabled,
    TypingStrictness? typingStrictness,
    bool? genderColours,
    bool? reminderEnabled,
    int? reminderMinutes,
    AppThemeMode? themeMode,
    bool? ttsBannerDismissed,
    bool? onlyOneVoiceNoticeShown,
    int? weeklyTarget,
    bool? reminderOfferShown,
  }) {
    return Settings(
      newItemsPerDay: newItemsPerDay ?? this.newItemsPerDay,
      maxReviewsPerSession: maxReviewsPerSession ?? this.maxReviewsPerSession,
      desiredRetention: desiredRetention ?? this.desiredRetention,
      voiceName: voiceName != null ? voiceName() : this.voiceName,
      voiceLocale: voiceLocale != null ? voiceLocale() : this.voiceLocale,
      speechSource: speechSource ?? this.speechSource,
      normalRate: normalRate ?? this.normalRate,
      slowRate: slowRate ?? this.slowRate,
      autoPlay: autoPlay ?? this.autoPlay,
      answerSounds: answerSounds ?? this.answerSounds,
      varyVoices: varyVoices ?? this.varyVoices,
      speakingEnabled: speakingEnabled ?? this.speakingEnabled,
      typingStrictness: typingStrictness ?? this.typingStrictness,
      genderColours: genderColours ?? this.genderColours,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      themeMode: themeMode ?? this.themeMode,
      ttsBannerDismissed: ttsBannerDismissed ?? this.ttsBannerDismissed,
      onlyOneVoiceNoticeShown:
          onlyOneVoiceNoticeShown ?? this.onlyOneVoiceNoticeShown,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      reminderOfferShown: reminderOfferShown ?? this.reminderOfferShown,
    );
  }

  /// Key → JSON-encodable value, for the settings table and backups.
  Map<String, Object?> toMap() => {
    'newItemsPerDay': newItemsPerDay,
    'maxReviewsPerSession': maxReviewsPerSession,
    'desiredRetention': desiredRetention,
    'voiceName': voiceName,
    'voiceLocale': voiceLocale,
    'speechSource': speechSource.name,
    'normalRate': normalRate,
    'slowRate': slowRate,
    'autoPlay': autoPlay,
    'answerSounds': answerSounds,
    'varyVoices': varyVoices,
    'speakingEnabled': speakingEnabled,
    'typingStrictness': typingStrictness.name,
    'genderColours': genderColours,
    'reminderEnabled': reminderEnabled,
    'reminderMinutes': reminderMinutes,
    'themeMode': themeMode.name,
    'ttsBannerDismissed': ttsBannerDismissed,
    'onlyOneVoiceNoticeShown': onlyOneVoiceNoticeShown,
    'weeklyTarget': weeklyTarget,
    'reminderOfferShown': reminderOfferShown,
  };

  /// Unknown keys are ignored; missing or malformed ones keep defaults.
  factory Settings.fromMap(Map<String, Object?> m) {
    const d = Settings();
    T pick<T>(String key, T fallback) {
      final v = m[key];
      return v is T ? v : fallback;
    }

    double pickDouble(String key, double fallback) {
      final v = m[key];
      return v is num ? v.toDouble() : fallback;
    }

    E pickEnum<E extends Enum>(String key, List<E> values, E fallback) {
      final v = m[key];
      return values.where((e) => e.name == v).firstOrNull ?? fallback;
    }

    return Settings(
      newItemsPerDay: pick(
        'newItemsPerDay',
        d.newItemsPerDay,
      ).clamp(newItemsRange.min, newItemsRange.max),
      maxReviewsPerSession: pick(
        'maxReviewsPerSession',
        d.maxReviewsPerSession,
      ).clamp(1, 1000),
      desiredRetention: pickDouble(
        'desiredRetention',
        d.desiredRetention,
      ).clamp(retentionRange.min, retentionRange.max),
      voiceName: m['voiceName'] is String ? m['voiceName']! as String : null,
      voiceLocale: m['voiceLocale'] is String
          ? m['voiceLocale']! as String
          : null,
      speechSource: pickEnum(
        'speechSource',
        SpeechSource.values,
        d.speechSource,
      ),
      normalRate: pickDouble('normalRate', d.normalRate).clamp(0.1, 1.0),
      slowRate: pickDouble('slowRate', d.slowRate).clamp(0.1, 1.0),
      autoPlay: pick('autoPlay', d.autoPlay),
      answerSounds: pick('answerSounds', d.answerSounds),
      varyVoices: pick('varyVoices', d.varyVoices),
      speakingEnabled: pick('speakingEnabled', d.speakingEnabled),
      typingStrictness: pickEnum(
        'typingStrictness',
        TypingStrictness.values,
        d.typingStrictness,
      ),
      genderColours: pick('genderColours', d.genderColours),
      reminderEnabled: pick('reminderEnabled', d.reminderEnabled),
      reminderMinutes: pick(
        'reminderMinutes',
        d.reminderMinutes,
      ).clamp(0, 24 * 60 - 1),
      themeMode: pickEnum('themeMode', AppThemeMode.values, d.themeMode),
      ttsBannerDismissed: pick('ttsBannerDismissed', d.ttsBannerDismissed),
      onlyOneVoiceNoticeShown: pick(
        'onlyOneVoiceNoticeShown',
        d.onlyOneVoiceNoticeShown,
      ),
      weeklyTarget: pick(
        'weeklyTarget',
        d.weeklyTarget,
      ).clamp(weeklyTargetRange.min, weeklyTargetRange.max),
      reminderOfferShown: pick('reminderOfferShown', d.reminderOfferShown),
    );
  }

  @override
  List<Object?> get props => [toMap()];
}
