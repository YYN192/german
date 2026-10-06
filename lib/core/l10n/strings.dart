/// Every English UI string in one place (see DECISIONS.md: a constants
/// class instead of ARB, since the UI is English-only).
abstract final class S {
  static const appName = 'Stufe';

  /// [one] for exactly 1, otherwise [many] (default: [one] + s), so a
  /// count never reads "1 entries".
  static String plural(int n, String one, [String? many]) =>
      n == 1 ? one : many ?? '${one}s';

  // Tabs
  static const today = 'Today';
  static const learn = 'Learn';
  static const library = 'Library';
  static const progress = 'Progress';
  static const settings = 'Settings';

  // Today
  static const startSession = 'Start session';
  static const quick5 = 'Quick 5';
  static const quick5Sub = 'Five minutes of due reviews';
  static const weakSpots = 'Weak spots';
  static const studyCalendar = 'Last 14 days';
  static String todaySummary(int due, int fresh, int minutes) =>
      '$due ${plural(due, 'review')} due · $fresh new available · '
      '~$minutes min';
  static const nothingDue = 'Nothing is due. You can learn new items or rest.';
  static const allDone = 'All caught up for today.';
  static const ttsMissingTitle = 'German voice not installed';
  static const ttsMissingBody =
      'Open Settings → System → Languages → Text-to-speech → Google Speech '
      'Services → Install voice data → German. Stufe works without audio, but '
      'listening practice needs it.';
  static const openTtsSettings = 'Open TTS settings';
  static const voiceSourceTitle = 'Voice';
  static const voiceSourcePhone = 'Phone voice';
  static const voiceSourceBundled = 'Stufe voices';
  static const voiceSourcePhoneHint =
      "Your phone's own text-to-speech engine speaks everything.";
  static const voiceSourceBundledHint =
      'Recordings built into Stufe speak the course: two voices, offline. '
      "Your own cards still use the phone's voice.";
  static const phoneVoiceForOwnCards = 'Phone voice (your own cards)';
  static const dismiss = 'Dismiss';

  // Session
  static const check = 'Check';
  static const continueLabel = 'Continue';
  static const finish = 'Finish';
  static const show = 'Show';
  static const hint = 'Hint';
  static const iKnewIt = 'I knew it';
  static const markedCorrect = 'Marked as correct.';
  static const rule = 'Rule';
  static const correct = 'Correct';
  static const almost = 'Almost';
  static const notQuite = 'Not quite';
  static const typeHere = 'Type the German';
  static const again = 'Again';
  static const hard = 'Hard';
  static const good = 'Good';
  static const easy = 'Easy';
  static const retry = 'Once more';
  static const newItem = 'New';
  static const addMnemonic = 'Add a memory hook (optional)';
  static const mnemonic = 'Your memory hook';
  static const example = 'Example';
  static const whatItMeans = 'What does it mean?';
  static const pickArticle = 'Which article?';
  static const typePlural = 'Type the plural';
  static const pickPlural = 'Pick the plural';
  static const hasPlural = 'Does it have a plural?';
  static const fillGap = 'Fill the gap';
  static const pickObjectArticle = 'Pick the article: the noun is the object';
  static const typeObjectArticle = 'Type the article: the noun is the object';
  static const pickAuxiliary = 'Perfekt: haben or sein?';
  static const typePerfekt = 'Put it in the Perfekt';
  static const endSessionTitle = 'Finish this session?';
  static const endSessionBody = 'Everything you answered so far is saved.';
  static const keepGoing = 'Keep going';
  static const sessionFailed = 'Something went wrong';

  // Summary
  static const summaryTitle = 'Session summary';
  static const itemsDone = 'Items done';
  static const accuracy = 'First-try accuracy';
  static const time = 'Time';
  static const newWords = 'New words learned';
  static const toWatch = 'To watch';
  static const backToToday = 'Back to Today';

  // Leech
  static const makeItStick = 'Make it stick';
  static const leechBody =
      'This one keeps slipping. Write a short memory hook: it will show '
      'every time this item comes up.';
  static const suspendForNow = 'Suspend for now';
  static const saveHook = 'Save hook';
  static const skip = 'Skip';

  // Audio
  static const play = 'Play';
  static const playSlow = 'Play slowly';
  static const noAudio = 'Audio needs a German voice (see Today)';
  static const sayIt = 'Say it';
  static const listening = 'Listening…';
  static String understoodAs(String t) => 'Understood as: $t';
  static String heard(String t) => 'Heard: $t';
  static const sayItNote =
      'This checks whether a speech recogniser understands you, not whether '
      'you sound native.';

  // Library
  static String libraryCount(int n) => '$n ${plural(n, 'entry', 'entries')}';
  static const discardCardTitle = 'Discard this card?';
  static const discardCardBody = 'What you typed will be lost.';
  static const keepEditing = 'Keep editing';
  static const discard = 'Discard';

  // Content error
  static const contentError = 'Content error';
}
