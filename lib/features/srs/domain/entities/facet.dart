import 'package:equatable/equatable.dart';

import 'package:stufe/features/content/domain/entities/enums.dart';

/// One learnable, independently schedulable aspect of a content item
/// (§4.1). FSRS schedules facets, not items.
sealed class Facet extends Equatable {
  const Facet();

  /// Stable key stored in the database: `"$itemId|$key"` is the card id.
  String get key;

  /// Short label for the Library and stats.
  String get label;

  /// Parses a stored key.
  static Facet parse(String key) {
    if (key.startsWith('form:')) {
      final name = key.substring(5);
      final person = Person.values.where((p) => p.name == name);
      if (person.isEmpty) {
        throw FormatException('Unknown person in facet "$key"');
      }
      return FormFacet(person.first);
    }
    return switch (key) {
      'meaning' => const MeaningFacet(),
      'production' => const ProductionFacet(),
      'gender' => const GenderFacet(),
      'plural' => const PluralFacet(),
      'number' => const NumberCheckFacet(),
      'dictation' => const DictationFacet(),
      'conjugation' => const ConjugationFacet(),
      'name' => const LetterNameFacet(),
      'rule' => const SoundRuleFacet(),
      'discriminate' => const DiscriminateFacet(),
      'apply' => const RuleApplyFacet(),
      'produce' => const ProduceFacet(),
      'order' => const OrderFacet(),
      'recall' => const RecallFacet(),
      'acc' => const AccusativeFacet(),
      'perfekt' => const PerfektFacet(),
      _ => throw FormatException('Unknown facet "$key"'),
    };
  }

  @override
  List<Object?> get props => [key];
}

/// DE → EN (nouns, verbs, words).
final class MeaningFacet extends Facet {
  const MeaningFacet();
  @override
  String get key => 'meaning';
  @override
  String get label => 'Meaning';
}

/// EN → DE, nouns incl. article; also chunks.
final class ProductionFacet extends Facet {
  const ProductionFacet();
  @override
  String get key => 'production';
  @override
  String get label => 'Production';
}

final class GenderFacet extends Facet {
  const GenderFacet();
  @override
  String get key => 'gender';
  @override
  String get label => 'Article';
}

final class PluralFacet extends Facet {
  const PluralFacet();
  @override
  String get key => 'plural';
  @override
  String get label => 'Plural';
}

/// Singular-only / plural-only nouns (E05b).
final class NumberCheckFacet extends Facet {
  const NumberCheckFacet();
  @override
  String get key => 'number';
  @override
  String get label => 'Number';
}

final class DictationFacet extends Facet {
  const DictationFacet();
  @override
  String get key => 'dictation';
  @override
  String get label => 'Dictation';
}

/// The full present-tense table.
final class ConjugationFacet extends Facet {
  const ConjugationFacet();
  @override
  String get key => 'conjugation';
  @override
  String get label => 'Conjugation';
}

/// One unpredictable cell of a verb table.
final class FormFacet extends Facet {
  const FormFacet(this.person);
  final Person person;
  @override
  String get key => 'form:${person.name}';
  @override
  String get label => 'Form: ${person.label}';
}

final class LetterNameFacet extends Facet {
  const LetterNameFacet();
  @override
  String get key => 'name';
  @override
  String get label => 'Letter name';
}

final class SoundRuleFacet extends Facet {
  const SoundRuleFacet();
  @override
  String get key => 'rule';
  @override
  String get label => 'Sound';
}

final class DiscriminateFacet extends Facet {
  const DiscriminateFacet();
  @override
  String get key => 'discriminate';
  @override
  String get label => 'Hearing';
}

/// Apply a gender rule (or the capitalisation rule).
final class RuleApplyFacet extends Facet {
  const RuleApplyFacet();
  @override
  String get key => 'apply';
  @override
  String get label => 'Rule';
}

/// Pronouns and register phrases.
final class ProduceFacet extends Facet {
  const ProduceFacet();
  @override
  String get key => 'produce';
  @override
  String get label => 'Production';
}

final class OrderFacet extends Facet {
  const OrderFacet();
  @override
  String get key => 'order';
  @override
  String get label => 'Order';
}

/// A noun as a direct object: den/einen for masculine nouns, unchanged for
/// the others (the traps).
final class AccusativeFacet extends Facet {
  const AccusativeFacet();
  @override
  String get key => 'acc';
  @override
  String get label => 'Accusative';
}

/// A verb in the Perfekt: haben or sein, and the Partizip II.
final class PerfektFacet extends Facet {
  const PerfektFacet();
  @override
  String get key => 'perfekt';
  @override
  String get label => 'Perfekt';
}

/// Learner-made free cards: self-graded recall only.
final class RecallFacet extends Facet {
  const RecallFacet();
  @override
  String get key => 'recall';
  @override
  String get label => 'Recall';
}
