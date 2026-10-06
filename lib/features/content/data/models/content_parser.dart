import 'package:stufe/features/content/data/models/json_reader.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/course.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/entities/guide.dart';

/// Everything one content file contributes. A file may hold any mix of
/// these keys (`items`, `sentences`, `errors`, …); see CONTENT_GUIDE.md.
final class ContentFileData {
  final items = <ContentItem>[];
  final guides = <Guide>[];
  final sentences = <SentenceEntry>[];
  final caseSentences = <CaseSentence>[];
  final errors = <ErrorEntry>[];
  final pronounSwaps = <PronounSwap>[];
  final situations = <Situation>[];
  final subjectContexts = <SubjectContext>[];
  final animalFamilies = <AnimalFamily>[];
  final spellingWords = <String>[];
  final timeBands = <TimeBand>[];

  /// The eight compass-point nouns, clockwise from north (E21).
  final compassPoints = <String>[];
}

/// Parsed `course.json`: the course plus the content files to load.
final class CourseManifest {
  const CourseManifest(this.course, this.files);
  final Course course;
  final List<String> files;
}

/// JSON → entity mapping. The JSON shapes never leave the data layer.
abstract final class ContentParser {
  static CourseManifest parseCourse(Object? json) {
    final r = JsonReader(json, 'course.json');
    final version = r.str('contentVersion');
    final files = <String>[];
    final lessons = <Lesson>[];
    var order = 0;
    for (final l in r.objects('lessons')) {
      final lessonId = l.str('id');
      files.addAll(l.strList('files'));
      final topics = <Topic>[];
      for (final t in l.objects('topics')) {
        final noun = t.has('newNoun') ? t.child('newNoun') : null;
        topics.add(
          Topic(
            id: t.str('id'),
            lessonId: lessonId,
            title: t.str('title'),
            subtitle: t.strOpt('subtitle') ?? '',
            order: order++,
            newNounOne: noun?.str('one'),
            newNounOther: noun?.str('other'),
          ),
        );
        files.addAll(t.strList('files'));
      }
      lessons.add(
        Lesson(
          id: lessonId,
          title: l.str('title'),
          subtitle: l.strOpt('subtitle') ?? '',
          topics: topics,
        ),
      );
    }
    final unique = <String>{};
    final surface = r.has('todaySurface')
        ? _todaySurface(r.child('todaySurface'))
        : null;
    return CourseManifest(
      Course(contentVersion: version, lessons: lessons, todaySurface: surface),
      [
        for (final f in files)
          if (unique.add(f)) f,
      ],
    );
  }

  static TodaySurface _todaySurface(JsonReader r) {
    final weekdays = r.strList('weekdays', required: true);
    final months = r.strList('months', required: true);
    if (weekdays.length != 7 || months.length != 12) {
      r.fail('needs 7 weekdays and 12 months');
    }
    int minute(JsonReader g, String key) {
      final m = RegExp(r'^(\d\d):(\d\d)$').firstMatch(g.str(key));
      if (m == null) {
        g.fail('"$key" must be HH:MM');
      }
      return int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!);
    }

    return TodaySurface(
      weekdayItemIds: weekdays,
      monthItemIds: months,
      greetings: [
        for (final g in r.objects('greetings'))
          SurfaceGreeting(
            fromMinute: minute(g, 'from'),
            toMinute: minute(g, 'to'),
            german: g.str('de'),
            requires: g.strList('requires'),
          ),
      ],
    );
  }

  static ContentFileData parseFile(String path, Object? json) {
    final r = JsonReader(json, path);
    final data = ContentFileData();
    for (final item in r.objects('items', label: (i) => _itemLabel(r, i))) {
      data.items.add(parseItem(item));
    }
    for (final g in r.objects('guides')) {
      data.guides.add(_guide(g));
    }
    for (final s in r.objects('sentences')) {
      data.sentences.add(_sentence(s));
    }
    for (final s in r.objects('caseSentences')) {
      data.caseSentences.add(
        CaseSentence(
          id: s.str('id'),
          de: s.str('de'),
          en: s.str('en'),
          nounId: s.strOpt('nounId'),
          pronounId: s.strOpt('pronounId'),
          gap: s.str('gap'),
          verbId: s.strOpt('verbId'),
          person: s.enumOpt('person', Person.values),
        ),
      );
    }
    for (final e in r.objects('errors')) {
      data.errors.add(_error(e));
    }
    for (final s in r.objects('pronounSwaps')) {
      data.pronounSwaps.add(
        PronounSwap(
          id: s.str('id'),
          sentence: s.str('sentence'),
          subject: s.str('subject'),
          answer: s.str('answer'),
          pronounId: s.str('pronounId'),
          nounId: s.strOpt('nounId'),
        ),
      );
    }
    for (final s in r.objects('situations')) {
      data.situations.add(
        Situation(
          id: s.str('id'),
          situation: s.str('situation'),
          answer: s.str('answer'),
          reason: s.str('reason'),
        ),
      );
    }
    for (final c in r.objects('subjectContexts')) {
      data.subjectContexts.add(
        SubjectContext(
          id: c.str('id'),
          sentence: c.str('sentence'),
          context: c.str('context'),
          meaning: c.enumValue('meaning', SieMeaning.values),
          added: c.boolean('added'),
        ),
      );
    }
    for (final f in r.objects('animalFamilies')) {
      data.animalFamilies.add(
        AnimalFamily(
          id: f.str('id'),
          umbrellaId: f.str('umbrellaId'),
          maleId: f.str('maleId'),
          femaleId: f.str('femaleId'),
          youngId: f.str('youngId'),
        ),
      );
    }
    data.spellingWords.addAll(r.strList('spellingWords'));
    data.compassPoints.addAll(r.strList('compassPoints'));
    for (final b in r.objects('timeBands')) {
      data.timeBands.add(
        TimeBand(
          fromHour: b.integer('fromHour'),
          toHour: b.integer('toHour'),
          itemId: b.str('itemId'),
        ),
      );
    }
    return data;
  }

  static String _itemLabel(JsonReader file, int i) {
    final list = file.map['items'];
    if (list is List<Object?> && i < list.length) {
      final m = list[i];
      if (m is Map<String, Object?> && m['id'] is String) {
        return m['id']! as String;
      }
    }
    return 'items[$i]';
  }

  /// Parses one item object (also used for learner-made cards).
  static ContentItem parseItem(JsonReader r) {
    final kind = r.str('kind');
    final id = r.str('id');
    final topicIds = r.strList('topicIds', required: true);
    final english = r.str('english');
    final alts = r.strList('englishAlternatives');
    return switch (kind) {
      'noun' => _noun(r, id, topicIds, english, alts),
      'verb' => _verb(r, id, topicIds, english, alts),
      'word' => Word(
        id: id,
        topicIds: topicIds,
        english: english,
        englishAlternatives: alts,
        german: r.str('german'),
        pos: r.enumValue('pos', WordPos.values),
        examples: _examples(r),
      ),
      'letter' => Letter(
        id: id,
        topicIds: topicIds,
        english: english,
        glyph: r.str('glyph'),
        spokenName: r.str('spokenName'),
        ipa: r.str('ipa'),
        hint: r.str('hint'),
        confusableIds: r.strList('confusableIds'),
      ),
      'soundRule' => SoundRule(
        id: id,
        topicIds: topicIds,
        english: english,
        spelling: r.str('spelling'),
        position: r.enumValue('position', SoundPosition.values),
        ipa: r.str('ipa'),
        hint: r.str('hint'),
        examples: [
          for (final e in r.strList('examples', required: true)) _marked(r, e),
        ],
        length: r.enumOpt('length', VowelLength.values),
        confusableIds: r.strList('confusableIds'),
      ),
      'minimalPair' => MinimalPair(
        id: id,
        topicIds: topicIds,
        english: english,
        a: r.str('a'),
        b: r.str('b'),
        aEnglish: r.str('aEnglish'),
        bEnglish: r.str('bEnglish'),
        contrast: r.str('contrast'),
        soundRuleId: r.str('soundRuleId'),
        aIsLessonWord: r.boolean('aIsLessonWord'),
        bIsLessonWord: r.boolean('bIsLessonWord'),
        wideEdit: r.boolean('wideEdit'),
      ),
      'genderRule' => GenderRule(
        id: id,
        topicIds: topicIds,
        english: english,
        gender: r.enumOpt('gender', Gender.values),
        reliability: r.enumValue('reliability', Reliability.values),
        suffixes: r.strList('suffixes'),
        exampleNounIds: r.strList('exampleNounIds'),
        exceptionNounIds: r.strList('exceptionNounIds'),
        note: r.strOpt('note'),
      ),
      'phrase' => Phrase(
        id: id,
        topicIds: topicIds,
        english: english,
        german: r.str('german'),
        register: r.enumValue('register', Register.values),
        pairId: r.strOpt('pairId'),
        accepted: r.strList('accepted'),
      ),
      'chunk' => Chunk(
        id: id,
        topicIds: topicIds,
        english: english,
        german: r.str('german'),
        accepted: r.strList('accepted'),
        note: r.strOpt('note'),
      ),
      'sequenceSet' => SequenceSet(
        id: id,
        topicIds: topicIds,
        english: english,
        orderedItemIds: r.strList('orderedItemIds', required: true),
      ),
      'pronoun' => PronounItem(
        id: id,
        topicIds: topicIds,
        english: english,
        englishAlternatives: alts,
        pronoun: r.str('pronoun'),
        person: r.enumValue('person', Person.values),
        accusative: r.strOpt('accusative'),
      ),
      'freeCard' => FreeCard(
        id: id,
        topicIds: topicIds,
        english: english,
        front: r.str('front'),
      ),
      _ => r.fail('unknown kind "$kind"'),
    };
  }

  static MarkedWord _marked(JsonReader r, String raw) {
    try {
      return MarkedWord.parse(raw);
    } on FormatException catch (e) {
      r.fail(e.message);
    }
  }

  static Noun _noun(
    JsonReader r,
    String id,
    List<String> topicIds,
    String english,
    List<String> alts,
  ) {
    final transfer = r.boolean('isTransferOnly');
    final number = r.has('number')
        ? r.enumValue('number', NounNumber.values)
        : NounNumber.both;
    return Noun(
      id: id,
      topicIds: topicIds,
      english: english,
      englishAlternatives: alts,
      lemma: r.str('lemma'),
      gender: r.enumOpt('gender', Gender.values),
      number: number,
      plural: r.strOpt('plural'),
      pluralAlternatives: r.strList('pluralAlternatives'),
      pluralPattern:
          r.enumOpt('pluralPattern', PluralPattern.values) ??
          PluralPattern.notApplicable,
      practisePlural: r.boolean('practisePlural', fallback: !transfer),
      hint: r.strOpt('hint'),
      examples: _examples(r),
      ruleIds: r.strList('ruleIds'),
      transferOnly: transfer,
      properNoun: r.boolean('properNoun'),
      usuallyNoArticle: r.boolean('usuallyNoArticle'),
      notes: r.strOpt('notes'),
      added: r.boolean('added'),
      nominalisedFrom: r.strOpt('nominalisedFrom'),
      userMade: r.boolean('userMade'),
    );
  }

  static Verb _verb(
    JsonReader r,
    String id,
    List<String> topicIds,
    String english,
    List<String> alts,
  ) {
    final table = r.child('present');
    final present = <Person, List<String>>{};
    for (final p in Person.values) {
      final forms = table.strList(p.name, required: true);
      if (forms.isEmpty) {
        table.fail('no form for ${p.name}');
      }
      present[p] = forms;
    }
    final overrides = <Person, String>{};
    if (r.has('overrides')) {
      final o = r.child('overrides');
      for (final entry in o.map.keys) {
        final person = Person.values.where((p) => p.name == entry);
        if (person.isEmpty) {
          o.fail('unknown person "$entry"');
        }
        overrides[person.first] = o.str(entry);
      }
    }
    PrincipalParts? parts;
    if (r.has('principalParts')) {
      final p = r.child('principalParts');
      parts = PrincipalParts(
        praeteritum: p.str('praeteritum'),
        partizip2: p.str('partizip2'),
        auxiliary: p.str('auxiliary'),
      );
    }
    return Verb(
      id: id,
      topicIds: topicIds,
      english: english,
      englishAlternatives: alts,
      infinitive: r.str('infinitive'),
      group: r.enumValue('group', VerbGroup.values),
      present: present,
      overrides: overrides,
      principalParts: parts,
      meaningOnly: r.boolean('meaningOnly'),
      transferOnly: r.boolean('isTransferOnly'),
      examples: _examples(r),
      notes: r.strOpt('notes'),
    );
  }

  static List<ExampleSentence> _examples(JsonReader r) => [
    for (final e in r.objects('examples'))
      ExampleSentence(
        de: e.str('de'),
        en: e.str('en'),
        clozeGaps: [for (final c in e.objects('cloze')) c.str('gap')],
        added: e.boolean('added'),
      ),
  ];

  static SentenceEntry _sentence(JsonReader s) {
    List<AnnotatedAnswer> annotated(String key) => [
      for (final a in s.objects(key))
        AnnotatedAnswer(text: a.str('text'), reason: a.str('reason')),
    ];
    return SentenceEntry(
      id: s.str('id'),
      de: s.str('de'),
      en: s.str('en'),
      accepted: s.strList('accepted'),
      almost: annotated('almost'),
      mistakes: annotated('mistakes'),
      verbId: s.strOpt('verbId'),
      person: s.enumOpt('person', Person.values),
      nounIds: s.strList('nounIds'),
      builder: s.boolean('builder'),
      clozeOnly: s.boolean('clozeOnly'),
    );
  }

  static ErrorEntry _error(JsonReader e) => ErrorEntry(
    id: e.str('id'),
    sentence: e.str('sentence'),
    correct: e.boolean('correct'),
    reason: e.str('reason'),
    wrongToken: e.strOpt('wrongToken'),
    fix: e.strOpt('fix'),
    verbId: e.strOpt('verbId'),
    person: e.enumOpt('person', Person.values),
    nounId: e.strOpt('nounId'),
    phraseId: e.strOpt('phraseId'),
    grammar: e.enumOpt('grammar', ErrorGrammar.values),
  );

  static Guide _guide(JsonReader g) {
    final topicId = g.str('topicId');
    final cards = <GuideCard>[];
    for (final c in g.objects('cards')) {
      cards.add(switch (c.str('type')) {
        'tryFirst' => TryFirstCard(
          prompt: c.str('prompt'),
          options: c.strList('options', required: true),
          answer: c.integer('answer'),
          explanation: c.str('explanation'),
          audio: c.strOpt('audio'),
          revealAudio: c.strOpt('revealAudio'),
        ),
        'text' => TextCard(
          title: c.str('title'),
          body: c.str('body'),
          examples: _examples(c),
        ),
        'table' => TableCard(
          title: c.str('title'),
          columns: c.strList('columns', required: true),
          rows: [
            for (final row in (c.map['rows'] as List<Object?>? ?? const []))
              [
                for (final cell in (row as List<Object?>? ?? const []))
                  cell.toString(),
              ],
          ],
          audioColumns: c.intList('audioColumns'),
          note: c.strOpt('note'),
        ),
        'reference' => ReferenceCard(
          kind: c.enumValue('ref', ReferenceKind.values),
          title: c.str('title'),
          body: c.strOpt('body'),
          ids: c.strList('ids'),
          gender: c.enumOpt('gender', Gender.values),
        ),
        'verbTable' => VerbTableCard(
          title: c.str('title'),
          verbIds: c.strList('verbIds', required: true),
          body: c.strOpt('body'),
          note: c.strOpt('note'),
        ),
        'practise' => PractiseCard(
          exerciseCodes: c.strList('exercises', required: true),
        ),
        final other => c.fail('unknown guide card type "$other"'),
      });
    }
    return Guide(topicId: topicId, cards: cards);
  }
}
