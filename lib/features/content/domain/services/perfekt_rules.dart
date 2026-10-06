import 'package:stufe/features/content/domain/entities/content_item.dart';

/// Why [verb] takes its auxiliary in the Perfekt.
String auxiliaryRule(Verb verb) {
  final parts = verb.principalParts!;
  if (parts.auxiliary == verb.infinitive) {
    return '${verb.infinitive} takes ${parts.auxiliary} itself.';
  }
  return parts.auxiliary == 'sein'
      ? '${verb.infinitive} takes sein: movement to a place.'
      : '${verb.infinitive} takes haben, like most verbs.';
}

/// How [verb]'s Partizip II is built.
String participleRule(Verb verb) {
  final p2 = verb.principalParts!.partizip2;
  final inf = verb.infinitive;
  final stem = inf.endsWith('en')
      ? inf.substring(0, inf.length - 2)
      : inf.substring(0, inf.length - 1);
  if (p2 == 'ge${stem}t') {
    return 'Regular: ge- + stem + -t: $p2.';
  }
  if (p2 == 'ge${stem}et') {
    return 'Regular, stem in -d/-t/-n: ge- + stem + -et: $p2.';
  }
  if (!p2.startsWith('ge')) {
    return 'No ge- after an unstressed prefix: $p2.';
  }
  return p2.endsWith('t')
      ? 'Mixed verb: the vowel changes, but it ends in -t: $p2.'
      : 'Strong verb: it ends in -en: $p2.';
}
