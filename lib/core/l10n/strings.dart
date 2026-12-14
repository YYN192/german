/// Every English UI string in one place (see DECISIONS.md: a constants
/// class instead of ARB, since the UI is English-only).
abstract final class S {
  static const appName = 'Stufe';
  static const subtitle = 'One step ahead of forgetting.';

  static const privacy = 'Privacy';
  static const privacyPoints =
      '• No accounts, no ads, no analytics. Stufe has no internet '
      'permission in its release build.\n'
      '• Your progress stays on this device. Backups are files you save or '
      'share yourself.\n'
      '• Audio uses your phone’s own text-to-speech engine, or, if you '
      'choose “Stufe voices”, recordings built into the app.\n'
      '• “Say it” uses your phone’s speech recogniser. Stufe asks it to work '
      'offline first and asks again without that if an attempt fails. The '
      'recogniser may then, and on some phones even on the first try, send '
      'what you say to its online service. Stufe itself sends nothing. You '
      'can turn Speaking exercises off in Settings.';

  // The GPL's "Appropriate Legal Notices" (sections 0 and 5d), on About.
  static const licence = 'Licence';
  static const licences = 'Licences';
  static const copyright = '© 2026 Yavor Nikolov and Viktor Devanathan';
  static const licenceNotice =
      'Stufe is free software: you may share and change it under the GNU '
      'General Public License version 3. It comes with no warranty, to the '
      'extent permitted by law. To read the licence, open Licences and choose '
      '“stufe”.';
  static const sourceCode = 'Source code';
  static const sourceUrl = 'https://github.com/YYN192/german';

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

  // Today (copy: docs/TODAY_DECISION.md → Copy)
  // Streak and XP (BRIEF R10 as amended 2026-12-01): counts, never guilt.
  static const streakLabel = 'day streak';
  static const xpLabel = 'XP';
  static const bestStreak = 'best streak';
  static const masteredLabel = 'mastered';
  static const emptyChart = 'Shows up after your first reviews.';
  static String streakDay(int n) => 'Day $n of your streak.';
  static const streakStarted = 'Your streak has started.';
  static const restDayForgiven = 'Rest day, forgiven';

  // Milestones and the summary (docs/HOOKED_ANALYSIS.md): real
  // achievements only, said once, calmly.
  static const todayCounts = 'Today counts for your streak.';
  static String streakMilestone(int n) => '$n days in a row.';
  static String newBestStreak(int n) => 'Your best streak yet: $n days.';
  static String xpMilestone(String n) => '$n XP in total.';
  static const addHookHint = 'Tap a word to give it a memory hook.';
  static const plentyToday =
      'That was a long session. Practice spread over several days helps '
      'memory more than one long sitting.';
  static const greetMorning = 'Good morning.';
  static const greetDay = 'Hello.';
  static const greetEvening = 'Good evening.';
  static const greetLate = 'It’s late.';
  static const welcomeBack = 'Welcome back.';
  static const hearInGerman = 'Hear it in German';
  static String planBoth(int r, int n) =>
      '$r ${plural(r, 'review')} and $n new.';
  static String planReviews(int r) => '$r ${plural(r, 'review')} today.';
  static String planNew(int n) => '$n new today.';
  static String minutes(int m) => 'About $m ${plural(m, 'minute')}.';
  static String capReached(int cap) => 'You’ve had today’s $cap new.';
  static const courseIntroduced = 'Everything in the course is introduced.';
  static String newOnlySub(String topic) =>
      'From $topic. Nothing to review yet.';
  static String continuing(int done, int left) =>
      'You’ve done $done today. $left to go.';
  static String lineReviews(int r) => '$r ${plural(r, 'review')}';
  static String lineNew(int n, String? topic) =>
      topic == null ? '$n new' : '$n new · $topic';
  static String lineCatchUp(int take, int due) =>
      '$take of the $due waiting reviews';
  static const catchUpNote =
      'Starting with the ones you’re most likely to still know.';
  static String overloadedHero(int take, int due) =>
      '$take of $due reviews today.';
  static const overloadedSub =
      'That’s more than one sitting should hold, so today takes the ones '
      'you’re most likely to still know.';
  static String paceLine(int days) =>
      'At this pace you’re caught up in about $days days. New material '
      'waits until then.';
  static const paceLong =
      'This will take a while at your usual pace. New material waits until '
      'you’ve caught up.';
  static const recallAll =
      'Almost all of it is still there: you’d likely recall nearly every '
      'word.';
  static String recallHigh(int n) =>
      'Most of it is still there: you’d likely recall about $n in 10 of '
      'your words.';
  static String recallLow(int n) =>
      'About $n in 10 of your words are still within reach. The rest come '
      'back faster the second time.';
  static const firstRunHero = 'Your first page.';
  static String firstRunSub(String topic, int n, String noun, int m) =>
      'Start with the first step, $topic: $n new $noun. ${minutes(m)}';
  static const firstRunExplainer =
      'Each day, Stufe asks you to recall what you’ve learned just before '
      'you’d forget it, and adds a few new things. This page tells you what '
      'today holds.';
  static const finishedHero = 'Today’s page is done.';

  /// Under a minute of practice shows no time rather than rounding up.
  static String finishedStats(int answers, int correct, int min) =>
      '$answers ${plural(answers, 'answer')}, $correct right the first '
      'time.${min == 0 ? '' : ' $min ${plural(min, 'minute')}.'}';
  static String tomorrow(int r, int m) =>
      'Tomorrow: about $r ${plural(r, 'review')}, $m ${plural(m, 'minute')}.';
  static String catchUpTomorrow(int take, int waiting) =>
      'Tomorrow: $take of the $waiting reviews due by then.';
  static String nextOn(String weekday) => 'Next reviews: $weekday.';
  static const nothingScheduled = 'Nothing is scheduled yet.';
  static const nothingDueHero = 'Nothing is due today.';
  static const ifYouWantMore = 'If you want more';
  static String practiseSlipping(int n) =>
      'Practise $n slipping ${plural(n, 'word')}';
  static String readGuide(String topic) => 'Read the guide: $topic';
  static String practiseStep(String topic) => 'Practise the step: $topic';
  static const allForToday = 'That’s all for today.';
  static const lateNote =
      'Five minutes now and the rest tomorrow works well. Sleep between '
      'sessions helps you keep what you practise.';
  static const btnStart = 'Start';
  static const btnContinue = 'Continue';
  static const btnBegin = 'Begin';
  static const btnCatchUp = 'Start catching up';
  static const btnFive = 'Just 5 minutes';
  static const btnRetry = 'Try again';
  static const weekTitle = 'This week';
  static String weekOfTarget(int d, int t) => 'This week · $d of $t days';
  static String weekGoalReached(int d) => 'This week · $d days. Goal reached.';
  static const weekFresh = 'A new week starts every Monday.';
  static String weekSemantics(List<String> days, int d, int t) => days.isEmpty
      ? 'This week: no days studied yet. $d of $t days.'
      : 'This week: studied on ${days.join(', ')}. $d of $t days.';
  static String courseStep(String unit, int step, int total) =>
      '$unit · Step $step of $total';
  static String courseAllStarted(String unit, int total) =>
      '$unit · All $total steps started';
  static String courseSecure(int p) => '$p% secure';
  static const courseGuide = 'Guide';
  static const courseOpen = 'Open';
  static String courseSemantics(
    String unit,
    int step,
    int total,
    String topic,
    int p,
  ) => '$unit, step $step of $total, $topic, $p percent secure';
  // Learn and the topic page (docs/research IMPLEMENTATION_AUDIT LE1, TO1).
  static const learnNext = 'Next';
  static String topicStarted(int started, int total) =>
      '$started of $total started';
  static const topicReadGuide = 'Read the guide';
  static const topicPractise = 'Practise this topic';
  static const topicActionsNote =
      'The guide is a few short cards that open with a question. '
      'Practice brings in new items five at a time.';
  static const topicItems = 'Items';
  static const noMatchesHint =
      'Try fewer filters, or search in English instead.';
  static const answerSoundsTitle = 'Answer sounds';
  static const answerSoundsSub =
      'A short tone with each answer and at the end of a session.';
  static const slippingTitle = 'Words that keep slipping';
  static String practiseThese(int n) =>
      n == 1 ? 'Practise this one' : 'Practise these $n';
  static const loadFailed = 'Today’s page couldn’t be loaded.';
  static String reminderOffer(String time) =>
      'Want a reminder at $time each day? You can turn it off in Settings.';
  static const reminderSet = 'Set reminder';
  static String reminderReviews(int n, int m) =>
      '$n ${plural(n, 'review')} ready. About $m ${plural(m, 'minute')}.';
  static String reminderBacklog(int n, int m) =>
      '$n reviews are waiting. Today’s part takes about $m '
      '${plural(m, 'minute')}.';
  static String reminderNew(int m) =>
      'New material is ready. About $m ${plural(m, 'minute')}.';
  static const reminderSubtitle =
      'One quiet notification a day with what’s due. It stops if you don’t '
      'open Stufe for a week.';
  static const reminderNo = 'No thanks';
  static const settingsWeeklyTarget = 'Days a week';
  static const settingsWeeklyTargetSub =
      'How many days a week you want to practise. Today shows your week '
      'against it. Nothing happens if you miss it.';
  static const planDone = 'done';
  static const planNotDone = 'not done';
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
      'Your phone’s own text-to-speech engine speaks everything.';
  static const voiceSourceBundledHint =
      'Recordings built into Stufe speak the course: two voices, offline. '
      'Your own cards still use the phone’s voice.';
  static const phoneVoiceForOwnCards = 'Phone voice (your own cards)';
  static const dismiss = 'Dismiss';

  // Session
  static const check = 'Check';
  static const typeAnswerPrompt = 'Type your answer';
  static const dontKnow = 'Don’t know';
  static String itemsLeft(int n) => '$n left';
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
  static const sessionFailed = 'Something went wrong';

  // TalkBack only (#10): what colour and icons show on screen.
  static const choiceCorrect = 'correct answer';
  static const choiceWrong = 'your answer, wrong';
  static const partCorrect = 'right';
  static const partAlmost = 'almost';
  static const partWrong = 'wrong';
  static const blank = 'blank';
  static const highlightedLabel = 'highlighted';
  static const yourAnswerLabel = 'Your answer: ';
  static const correctAnswerLabel = 'Correct answer: ';

  /// "1 minute 22 seconds": TalkBack may read "1m 22s" as metres.
  static String durationSpoken(int minutes, int seconds) => [
    if (minutes > 0) '$minutes ${plural(minutes, 'minute')}',
    if (seconds > 0 || minutes == 0) '$seconds ${plural(seconds, 'second')}',
  ].join(' ');
  static String insertLetter(String letter) => letter != letter.toLowerCase()
      ? 'Insert capital $letter'
      : 'Insert $letter';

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
  static const micDenied =
      'Microphone permission denied, so speaking steps are now off. To use '
      'them, allow the microphone for Stufe in Android settings, then turn '
      'on Speaking exercises in Settings.';
  static String understoodAs(String t) => 'Understood as: $t';
  static String heard(String t) => 'Heard: $t';
  static const sayItNote =
      'This checks whether a speech recogniser understands you, not whether '
      'you sound native.';

  // Library
  static String libraryCount(int n) => '$n ${plural(n, 'entry', 'entries')}';
  // Part-of-speech tags on Library rows (eyebrows).
  static const posAdjective = 'adj';
  static const posAdverb = 'adv';
  static const posNumber = 'num';
  static const posPronoun = 'pron';
  static const posFunction = 'func';
  static const posInterjection = 'interj';
  static const discardCardTitle = 'Discard this card?';
  static const discardCardBody = 'What you typed will be lost.';
  static const keepEditing = 'Keep editing';
  static const discard = 'Discard';

  // Content error
  static const contentError = 'Content error';
}
