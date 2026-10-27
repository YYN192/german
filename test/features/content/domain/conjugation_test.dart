import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';

/// §9.7.5: unit-test every lesson verb + every transfer verb.
const _tables = <String, (VerbGroup, String)>{
  'lernen': (VerbGroup.regular, 'lerne lernst lernt lernen lernt lernen'),
  'wohnen': (VerbGroup.regular, 'wohne wohnst wohnt wohnen wohnt wohnen'),
  'kommen': (VerbGroup.regular, 'komme kommst kommt kommen kommt kommen'),
  'leben': (VerbGroup.regular, 'lebe lebst lebt leben lebt leben'),
  'hören': (VerbGroup.regular, 'höre hörst hört hören hört hören'),
  'spielen': (
    VerbGroup.regular,
    'spiele spielst spielt spielen spielt spielen',
  ),
  'singen': (VerbGroup.regular, 'singe singst singt singen singt singen'),
  'machen': (VerbGroup.regular, 'mache machst macht machen macht machen'),
  'kochen': (VerbGroup.regular, 'koche kochst kocht kochen kocht kochen'),
  'sagen': (VerbGroup.regular, 'sage sagst sagt sagen sagt sagen'),
  'zahlen': (VerbGroup.regular, 'zahle zahlst zahlt zahlen zahlt zahlen'),
  'zählen': (VerbGroup.regular, 'zähle zählst zählt zählen zählt zählen'),
  'kennen': (VerbGroup.regular, 'kenne kennst kennt kennen kennt kennen'),
  'erzählen': (
    VerbGroup.regular,
    'erzähle erzählst erzählt erzählen erzählt erzählen',
  ),
  'stehen': (VerbGroup.regular, 'stehe stehst steht stehen steht stehen'),
  'schwimmen': (
    VerbGroup.regular,
    'schwimme schwimmst schwimmt schwimmen schwimmt schwimmen',
  ),
  'heißen': (VerbGroup.sibilantStem, 'heiße heißt heißt heißen heißt heißen'),
  'tanzen': (VerbGroup.sibilantStem, 'tanze tanzt tanzt tanzen tanzt tanzen'),
  'reisen': (VerbGroup.sibilantStem, 'reise reist reist reisen reist reisen'),
  'bilden': (VerbGroup.dentalStem, 'bilde bildest bildet bilden bildet bilden'),
  'zeichnen': (
    VerbGroup.dentalStem,
    'zeichne zeichnest zeichnet zeichnen zeichnet zeichnen',
  ),
  'bummeln': (
    VerbGroup.elnStem,
    'bummle bummelst bummelt bummeln bummelt bummeln',
  ),
  'sammeln': (
    VerbGroup.elnStem,
    'sammle sammelst sammelt sammeln sammelt sammeln',
  ),
  'klingeln': (
    VerbGroup.elnStem,
    'klingle klingelst klingelt klingeln klingelt klingeln',
  ),
  'lächeln': (
    VerbGroup.elnStem,
    'lächle lächelst lächelt lächeln lächelt lächeln',
  ),
  'schlafen': (
    VerbGroup.aToAe,
    'schlafe schläfst schläft schlafen schlaft schlafen',
  ),
  'fahren': (VerbGroup.aToAe, 'fahre fährst fährt fahren fahrt fahren'),
  'waschen': (VerbGroup.aToAe, 'wasche wäschst wäscht waschen wascht waschen'),
  'gefallen': (
    VerbGroup.aToAe,
    'gefalle gefällst gefällt gefallen gefallt gefallen',
  ),
  'braten': (VerbGroup.aToAe, 'brate brätst brät braten bratet braten'),
  'backen': (VerbGroup.aToAe, 'backe bäckst bäckt backen backt backen'),
  'laufen': (VerbGroup.aToAe, 'laufe läufst läuft laufen lauft laufen'),
  'sprechen': (
    VerbGroup.eToI,
    'spreche sprichst spricht sprechen sprecht sprechen',
  ),
  'helfen': (VerbGroup.eToI, 'helfe hilfst hilft helfen helft helfen'),
  'geben': (VerbGroup.eToI, 'gebe gibst gibt geben gebt geben'),
  'essen': (VerbGroup.eToI, 'esse isst isst essen esst essen'),
  'vergessen': (
    VerbGroup.eToI,
    'vergesse vergisst vergisst vergessen vergesst vergessen',
  ),
  'treffen': (VerbGroup.eToI, 'treffe triffst trifft treffen trefft treffen'),
  'lesen': (VerbGroup.eToIe, 'lese liest liest lesen lest lesen'),
  'sehen': (VerbGroup.eToIe, 'sehe siehst sieht sehen seht sehen'),
  // Transfer verbs.
  'arbeiten': (
    VerbGroup.dentalStem,
    'arbeite arbeitest arbeitet arbeiten arbeitet arbeiten',
  ),
  'finden': (VerbGroup.dentalStem, 'finde findest findet finden findet finden'),
  'öffnen': (VerbGroup.dentalStem, 'öffne öffnest öffnet öffnen öffnet öffnen'),
  'rechnen': (
    VerbGroup.dentalStem,
    'rechne rechnest rechnet rechnen rechnet rechnen',
  ),
  'sitzen': (VerbGroup.sibilantStem, 'sitze sitzt sitzt sitzen sitzt sitzen'),
  'küssen': (VerbGroup.sibilantStem, 'küsse küsst küsst küssen küsst küssen'),
  'tragen': (VerbGroup.aToAe, 'trage trägst trägt tragen tragt tragen'),
  'werfen': (VerbGroup.eToI, 'werfe wirfst wirft werfen werft werfen'),
  'sterben': (VerbGroup.eToI, 'sterbe stirbst stirbt sterben sterbt sterben'),
  'empfehlen': (
    VerbGroup.eToIe,
    'empfehle empfiehlst empfiehlt empfehlen empfehlt empfehlen',
  ),
  'stehlen': (
    VerbGroup.eToIe,
    'stehle stiehlst stiehlt stehlen stehlt stehlen',
  ),
};

Verb _verb(String inf, VerbGroup group, {Map<Person, String>? overrides}) {
  final table = predictPresent(inf, group, overrides: overrides);
  return Verb(
    id: 'verb-$inf',
    topicIds: const [],
    english: '',
    infinitive: inf,
    group: group,
    present: {
      for (final e in table.entries) e.key: [e.value],
    },
    overrides: overrides ?? const {},
  );
}

void main() {
  group('predictPresent', () {
    for (final entry in _tables.entries) {
      test('Given ${entry.key}, when predicted, then the table matches', () {
        final (group, table) = entry.value;
        final expected = table.split(' ');
        final predicted = predictPresent(entry.key, group);
        expect([for (final p in Person.values) predicted[p]], expected);
      });
    }

    test('Given nehmen with overrides, then du nimmst, er nimmt', () {
      final t = predictPresent(
        'nehmen',
        VerbGroup.eToI,
        overrides: {Person.du: 'nimmst', Person.erSieEs: 'nimmt'},
      );
      expect(t.values, [
        'nehme',
        'nimmst',
        'nimmt',
        'nehmen',
        'nehmt',
        'nehmen',
      ]);
    });

    // Forms the source material got wrong; the engine must not repeat them.
    for (final (inf, group, person, form) in [
      ('schlafen', VerbGroup.aToAe, Person.ihr, 'schlaft'),
      ('geben', VerbGroup.eToI, Person.ihr, 'gebt'),
      ('sehen', VerbGroup.eToIe, Person.erSieEs, 'sieht'),
    ]) {
      test('Given $inf for $person, then "$form", not the source typo', () {
        expect(predictPresent(inf, group)[person], form);
      });
    }
  });

  group('stem shape', () {
    for (final stem in [
      'bild',
      'zeichn',
      'öffn',
      'rechn',
      'arbeit',
      'find',
      'atm',
    ]) {
      test('Given the stem "$stem", then it is dental (-e- is inserted)', () {
        expect(isDentalStem(stem), isTrue);
      });
    }

    for (final stem in [
      'lern',
      'wohn',
      'kenn',
      'komm',
      'schwimm',
      'nehm',
      'spiel',
    ]) {
      test('Given the stem "$stem", then it is not dental', () {
        expect(isDentalStem(stem), isFalse);
      });
    }

    for (final stem in ['heiß', 'tanz', 'reis', 'sitz', 'küss', 'ess']) {
      test('Given the stem "$stem", then it is sibilant', () {
        expect(isSibilantStem(stem), isTrue);
      });
    }

    test('Given the stem "wasch", then it is not sibilant', () {
      expect(isSibilantStem('wasch'), isFalse);
    });
  });

  group('unpredictablePersons', () {
    test('Given a vowel-change verb, then du and er get form facets', () {
      expect(unpredictablePersons(_verb('fahren', VerbGroup.aToAe)), {
        Person.du,
        Person.erSieEs,
      });
    });

    test('Given braten, then ihr joins du and er (t-stem)', () {
      expect(unpredictablePersons(_verb('braten', VerbGroup.aToAe)), {
        Person.du,
        Person.erSieEs,
        Person.ihr,
      });
    });

    test('Given a dental verb, then only ihr', () {
      expect(unpredictablePersons(_verb('bilden', VerbGroup.dentalStem)), {
        Person.ihr,
      });
    });

    test('Given a regular verb, then none', () {
      expect(unpredictablePersons(_verb('lernen', VerbGroup.regular)), isEmpty);
    });

    test('Given an -eln verb, then none', () {
      expect(
        unpredictablePersons(_verb('sammeln', VerbGroup.elnStem)),
        isEmpty,
      );
    });

    test('Given an irregular verb, then all six', () {
      const v = Verb(
        id: 'verb-sein',
        topicIds: [],
        english: 'to be',
        infinitive: 'sein',
        group: VerbGroup.irregular,
        present: {
          Person.ich: ['bin'],
          Person.du: ['bist'],
          Person.erSieEs: ['ist'],
          Person.wir: ['sind'],
          Person.ihr: ['seid'],
          Person.sieSie: ['sind'],
        },
      );
      expect(unpredictablePersons(v), Person.values.toSet());
    });
  });

  group('analyseForm', () {
    test('Given du liest, then stem lies + ending t, vowel "ie"', () {
      final a = analyseForm(_verb('lesen', VerbGroup.eToIe), Person.du);
      expect(a.stemPart, 'lies');
      expect(a.ending, 't');
      expect(a.form.substring(a.vowelStart!, a.vowelEnd), 'ie');
    });

    test('Given er brät, then no ending and ä highlighted', () {
      final a = analyseForm(_verb('braten', VerbGroup.aToAe), Person.erSieEs);
      expect(a.ending, '');
      expect(a.form.substring(a.vowelStart!, a.vowelEnd), 'ä');
    });

    test('Given du läufst, then äu highlighted and ending st', () {
      final a = analyseForm(_verb('laufen', VerbGroup.aToAe), Person.du);
      expect(a.ending, 'st');
      expect(a.form.substring(a.vowelStart!, a.vowelEnd), 'äu');
    });

    test('Given du nimmst (override), then ending st and i highlighted', () {
      final v = _verb(
        'nehmen',
        VerbGroup.eToI,
        overrides: {Person.du: 'nimmst', Person.erSieEs: 'nimmt'},
      );
      final a = analyseForm(v, Person.du);
      expect(a.ending, 'st');
      expect(a.form.substring(a.vowelStart!, a.vowelEnd), 'i');
    });

    test('Given ihr bildet, then ending et and no vowel change', () {
      final a = analyseForm(_verb('bilden', VerbGroup.dentalStem), Person.ihr);
      expect(a.ending, 'et');
      expect(a.vowelStart, isNull);
    });
  });
}
