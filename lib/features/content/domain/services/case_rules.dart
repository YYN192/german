import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

/// Why [noun] as a direct object takes the article it does, e.g.
/// "Masculine object: der → den." or "Feminine object: die stays die."
String accusativeRule(Noun noun, ArticleKind kind) {
  final nom = kind.nominative(noun.gender) ?? '';
  final acc = kind.accusative(noun.gender) ?? '';
  return switch (noun.gender) {
    Gender.masculine => 'Masculine object: $nom → $acc.',
    Gender.feminine => 'Feminine object: $nom stays $nom.',
    Gender.neuter => 'Neuter object: $nom stays $nom.',
    null => 'Plural object: $nom stays $nom.',
  };
}

/// The trap: a masculine-style object form on a noun that never changes.
String onlyMasculineChanges(Noun noun, ArticleKind kind) {
  final phrase = '${kind.nominative(noun.gender) ?? ''} ${noun.lemma}'.trim();
  return 'Only masculine changes: $phrase stays $phrase.';
}

/// The genders (null: plural) for which [form] is a nominative or
/// accusative article of [kind].
Set<Gender?> gendersOfForm(String form, ArticleKind kind) {
  final f = form.trim().toLowerCase();
  return {
    for (final g in <Gender?>[...Gender.values, null])
      if (kind.nominative(g) == f || kind.accusative(g) == f) g,
  };
}

/// Why [pronoun] takes its object form, e.g. "Object pronoun: ich → mich."
/// or "Object pronoun: sie stays sie."
String pronounAccusativeRule(PronounItem pronoun) {
  final acc = pronoun.accusative ?? pronoun.pronoun;
  return acc == pronoun.pronoun
      ? 'Object pronoun: ${pronoun.pronoun} stays $acc.'
      : 'Object pronoun: ${pronoun.pronoun} → $acc.';
}
