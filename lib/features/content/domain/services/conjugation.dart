/// The present-tense rule engine (§9.7.5). Pure Dart; used by the content
/// integrity test, the verb-group feedback (E15) and the ending highlight.
library;

import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

const _vowels = 'aeiouäöüy';

bool _isVowel(String ch) => _vowels.contains(ch.toLowerCase());

/// The present-tense stem: the infinitive minus -en, or minus -n for -eln
/// and -ern verbs.
String presentStem(String infinitive) {
  if (infinitive.endsWith('eln') || infinitive.endsWith('ern')) {
    return infinitive.substring(0, infinitive.length - 1);
  }
  if (infinitive.endsWith('en')) {
    return infinitive.substring(0, infinitive.length - 2);
  }
  if (infinitive.endsWith('n')) {
    return infinitive.substring(0, infinitive.length - 1);
  }
  return infinitive;
}

/// Stem ends in s, ß, z, tz or x: du adds only -t.
bool isSibilantStem(String stem) {
  if (stem.isEmpty) {
    return false;
  }
  final last = stem[stem.length - 1];
  return last == 's' || last == 'ß' || last == 'z' || last == 'x';
}

/// Stem ends in t or d, or in m/n after a consonant other than l, r, a
/// double m/n, or a length-marking h ("chn" qualifies, "hn" after a vowel
/// does not). These insert -e- in du, er/sie/es and ihr.
bool isDentalStem(String stem) {
  if (stem.isEmpty) {
    return false;
  }
  final last = stem[stem.length - 1];
  if (last == 't' || last == 'd') {
    return true;
  }
  if ((last == 'm' || last == 'n') && stem.length >= 2) {
    final before = stem[stem.length - 2];
    if (_isVowel(before)) {
      return false;
    }
    if ('lrmn'.contains(before)) {
      return false;
    }
    if (before == 'h') {
      // "chn" (zeichnen, rechnen) counts; vowel + h (wohnen) does not.
      return stem.length >= 3 && stem[stem.length - 3] == 'c';
    }
    return true;
  }
  return false;
}

/// Applies the du/er vowel change of [group] to [stem], or returns null when
/// the group has none.
String? changedStem(String stem, VerbGroup group) {
  switch (group) {
    case VerbGroup.aToAe:
      final au = stem.indexOf('au');
      final a = stem.indexOf('a');
      if (au >= 0 && au == a) {
        return stem.replaceRange(au, au + 2, 'äu');
      }
      if (a >= 0) {
        return stem.replaceRange(a, a + 1, 'ä');
      }
      return stem;
    case VerbGroup.eToI:
      final e = stem.lastIndexOf('e');
      return e < 0 ? stem : stem.replaceRange(e, e + 1, 'i');
    case VerbGroup.eToIe:
      final e = stem.lastIndexOf('e');
      return e < 0 ? stem : stem.replaceRange(e, e + 1, 'ie');
    case VerbGroup.regular:
    case VerbGroup.sibilantStem:
    case VerbGroup.dentalStem:
    case VerbGroup.elnStem:
    case VerbGroup.irregular:
      return null;
  }
}

/// Predicts the canonical present-tense table (§9.7.5).
Map<Person, String> predictPresent(
  String infinitive,
  VerbGroup group, {
  Map<Person, String>? overrides,
}) {
  final stem = presentStem(infinitive);
  final eln = infinitive.endsWith('eln');
  final ern = infinitive.endsWith('ern');
  final sibilant = isSibilantStem(stem);
  final dental = !eln && !ern && isDentalStem(stem);

  final table = <Person, String>{
    Person.ich: eln ? '${stem.substring(0, stem.length - 2)}le' : '${stem}e',
    Person.du: sibilant ? '${stem}t' : (dental ? '${stem}est' : '${stem}st'),
    Person.erSieEs: dental ? '${stem}et' : '${stem}t',
    Person.wir: (eln || ern) ? '${stem}n' : '${stem}en',
    Person.ihr: dental ? '${stem}et' : '${stem}t',
    Person.sieSie: (eln || ern) ? '${stem}n' : '${stem}en',
  };

  final changed = changedStem(stem, group);
  if (changed != null) {
    final changedSibilant = isSibilantStem(changed);
    final endsInT = changed.endsWith('t');
    // Dental insertion is skipped in vowel-changed cells.
    table[Person.du] = changedSibilant ? '${changed}t' : '${changed}st';
    table[Person.erSieEs] = endsInT ? changed : '${changed}t';
  }

  if (overrides != null) {
    table.addAll(overrides);
  }
  return table;
}

/// Cells whose form cannot be predicted from the regular pattern alone; each
/// gets its own `form:<person>` facet (§4.2).
Set<Person> unpredictablePersons(Verb verb) {
  if (verb.meaningOnly) {
    return const {};
  }
  if (verb.group == VerbGroup.irregular) {
    return Person.values.toSet();
  }
  final result = <Person>{};
  if (verb.group.changesVowel) {
    result.addAll([Person.du, Person.erSieEs]);
  }
  final stem = presentStem(verb.infinitive);
  if (!verb.infinitive.endsWith('eln') && isDentalStem(stem)) {
    result.add(Person.ihr);
  }
  result.addAll(verb.overrides.keys);
  return result;
}

/// How a conjugated form splits into stem and ending, for highlighting
/// (§10: stem neutral, ending tinted, changed vowel in a second accent).
final class FormAnatomy {
  const FormAnatomy({
    required this.form,
    required this.endingStart,
    this.vowelStart,
    this.vowelEnd,
  });

  final String form;

  /// Index where the ending starts (== form.length when there is none).
  final int endingStart;

  /// Changed stem vowel range, if any.
  final int? vowelStart;
  final int? vowelEnd;

  String get stemPart => form.substring(0, endingStart);
  String get ending => form.substring(endingStart);
}

const _endings = <Person, List<String>>{
  Person.ich: ['le', 'e'],
  Person.du: ['est', 'st', 't'],
  Person.erSieEs: ['et', 't', ''],
  Person.wir: ['en', 'n'],
  Person.ihr: ['et', 't'],
  Person.sieSie: ['en', 'n'],
};

/// Splits [form] of [verb] for [person] into stem + ending and locates a
/// changed stem vowel.
FormAnatomy analyseForm(Verb verb, Person person, [String? form]) {
  final f = form ?? verb.form(person);
  final stem = presentStem(verb.infinitive);
  final changed = verb.group.changesVowel
      ? changedStem(stem, verb.group)
      : null;
  final endings = _endings[person]!;
  final stems = [
    ?changed,
    stem,
    if (verb.infinitive.endsWith('eln')) stem.substring(0, stem.length - 2),
  ];

  var endingStart = -1;
  for (final s in stems) {
    if (f.startsWith(s) && endings.contains(f.substring(s.length))) {
      endingStart = s.length;
      break;
    }
  }
  if (endingStart < 0) {
    // Irregular or overridden form: take the longest regular ending.
    endingStart = f.length;
    for (final e in endings) {
      if (e.isNotEmpty && f.endsWith(e) && f.length > e.length) {
        endingStart = f.length - e.length;
        break;
      }
    }
  }

  int? vs;
  int? ve;
  final isChangedCell =
      (verb.group.changesVowel &&
          (person == Person.du || person == Person.erSieEs)) ||
      verb.overrides.containsKey(person);
  if (isChangedCell) {
    final stemPart = f.substring(0, endingStart);
    for (var i = 0; i < stemPart.length; i++) {
      if (i >= stem.length || stemPart[i] != stem[i]) {
        if (_isVowel(stemPart[i])) {
          vs = i;
          ve = i + 1;
          // "äu", "ie": cover both letters of the digraph.
          if (i + 1 < stemPart.length) {
            final two = stemPart.substring(i, i + 2);
            if (two == 'äu' || two == 'ie') {
              ve = i + 2;
            }
          }
        }
        break;
      }
    }
  }
  return FormAnatomy(
    form: f,
    endingStart: endingStart,
    vowelStart: vs,
    vowelEnd: ve,
  );
}

const _regularEndings = {
  Person.ich: '-e',
  Person.du: '-st',
  Person.erSieEs: '-t',
  Person.wir: '-en',
  Person.ihr: '-t',
  Person.sieSie: '-en',
};

/// One sentence on why [person]'s form of [verb] looks the way it does
/// (E13–E15 and E27 feedback).
String explainForm(Verb verb, Person person) {
  final form = verb.form(person);
  final label = person.label;
  if (verb.group == VerbGroup.irregular) {
    return '${verb.infinitive} is irregular: $label $form.';
  }
  if (verb.overrides.containsKey(person)) {
    return '${verb.infinitive} is special here: $label $form.';
  }
  final stem = presentStem(verb.infinitive);
  final eln = verb.infinitive.endsWith('eln');
  final ern = verb.infinitive.endsWith('ern');
  final vowelCell =
      verb.group.changesVowel &&
      (person == Person.du || person == Person.erSieEs);
  if (vowelCell) {
    final changed = changedStem(stem, verb.group)!;
    final extra = person == Person.du && isSibilantStem(changed)
        ? ' Stem in -s/-ß/-z: du adds only -t.'
        : person == Person.erSieEs && changed.endsWith('t')
        ? ' Stem in -t: er/sie/es adds nothing.'
        : '';
    return '${verb.group.rule}$extra';
  }
  if (verb.group.changesVowel) {
    return 'No vowel change for $label: $label $form.';
  }
  if (!eln &&
      !ern &&
      isDentalStem(stem) &&
      (person == Person.du ||
          person == Person.erSieEs ||
          person == Person.ihr)) {
    return 'Stem ends in -${stem[stem.length - 1]}: add -e- ($form).';
  }
  if (person == Person.du && isSibilantStem(stem)) {
    return 'Stem ends in -${stem[stem.length - 1]}: du adds only -t ($form).';
  }
  if (eln && person == Person.ich) {
    return '-eln verb: ich …le ($form).';
  }
  if ((eln || ern) && (person == Person.wir || person == Person.sieSie)) {
    return '-${eln ? 'eln' : 'ern'} verb: wir/sie/Sie add just -n ($form).';
  }
  return 'Ending for $label: ${_regularEndings[person]} ($form).';
}
