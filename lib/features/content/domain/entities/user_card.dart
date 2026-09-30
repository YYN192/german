import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/noun_morphology.dart';

/// What the "＋ My card" form produces (§6.6).
sealed class UserCardDraft {
  const UserCardDraft();

  /// Problems to fix before saving, keyed by field; empty when valid.
  Map<String, String> validate(Curriculum c, {String? editingId});

  /// The content item, with the learner's cards topic.
  ContentItem toItem(String id);
}

/// A noun with its article, as in the course.
final class UserNounDraft extends UserCardDraft {
  const UserNounDraft({
    required this.gender,
    required this.pluralOnly,
    required this.singular,
    required this.plural,
    required this.english,
    this.exampleDe = '',
    this.exampleEn = '',
  });

  /// Null only for plural-only nouns.
  final Gender? gender;
  final bool pluralOnly;

  /// The noun without its article ("Zug"); for a plural-only noun, the
  /// plural form ("Ferien").
  final String singular;

  /// Empty when the noun has no plural.
  final String plural;
  final String english;
  final String exampleDe;
  final String exampleEn;

  static String _clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Strips a typed article: "der Zug" → "Zug".
  static String withoutArticle(String s) =>
      _clean(s)
          .replaceFirst(RegExp(r'^(der|die|das)\s+', caseSensitive: false), '');

  String get lemma => withoutArticle(singular);
  String get pluralForm => withoutArticle(plural);

  @override
  Map<String, String> validate(Curriculum c, {String? editingId}) {
    final errors = <String, String>{};
    if (!pluralOnly && gender == null) {
      errors['gender'] = 'Choose der, die or das.';
    }
    bool capital(String s) => s.isNotEmpty && s[0] != s[0].toLowerCase();
    if (lemma.isEmpty) {
      errors['singular'] = 'Type the noun.';
    } else if (!capital(lemma)) {
      errors['singular'] = 'German nouns start with a capital letter.';
    }
    if (pluralForm.isNotEmpty && !capital(pluralForm)) {
      errors['plural'] = 'German nouns start with a capital letter.';
    }
    if (_clean(english).isEmpty) {
      errors['english'] = 'Type what it means.';
    }
    if (_clean(exampleDe).isEmpty != _clean(exampleEn).isEmpty) {
      errors[_clean(exampleDe).isEmpty ? 'exampleDe' : 'exampleEn'] =
          'Give the example in both languages, or neither.';
    }
    final twin = c.itemsOfType<Noun>().where(
      (n) =>
          n.id != editingId &&
          !n.isTransferOnly &&
          n.lemma == lemma &&
          n.gender == (pluralOnly ? null : gender),
    );
    if (lemma.isNotEmpty && twin.isNotEmpty) {
      errors['singular'] =
          '${twin.first.withArticle} is already in your '
          'cards or the course.';
    }
    return errors;
  }

  @override
  Noun toItem(String id) {
    final p = pluralForm;
    return Noun(
      id: id,
      topicIds: const [myCardsTopicId],
      english: _clean(english),
      lemma: lemma,
      gender: pluralOnly ? null : gender,
      number: pluralOnly
          ? NounNumber.pluralOnly
          : p.isEmpty
          ? NounNumber.singularOnly
          : NounNumber.both,
      plural: pluralOnly || p.isEmpty ? null : p,
      pluralPattern: pluralOnly || p.isEmpty
          ? PluralPattern.notApplicable
          : derivePluralPattern(lemma, p),
      practisePlural: !pluralOnly && p.isNotEmpty,
      examples: [
        if (_clean(exampleDe).isNotEmpty)
          ExampleSentence(de: _clean(exampleDe), en: _clean(exampleEn)),
      ],
      userMade: true,
    );
  }

  static UserNounDraft of(Noun n) => UserNounDraft(
    gender: n.gender,
    pluralOnly: n.isPluralOnly,
    singular: n.lemma,
    plural: n.plural ?? '',
    english: n.english,
    exampleDe: n.examples.firstOrNull?.de ?? '',
    exampleEn: n.examples.firstOrNull?.en ?? '',
  );
}

/// A free front/back flashcard (E01 only).
final class UserFreeDraft extends UserCardDraft {
  const UserFreeDraft({required this.front, required this.back});

  final String front;
  final String back;

  @override
  Map<String, String> validate(Curriculum c, {String? editingId}) => {
    if (front.trim().isEmpty) 'front': 'Type the front (German).',
    if (back.trim().isEmpty) 'back': 'Type the back.',
  };

  @override
  FreeCard toItem(String id) => FreeCard(
    id: id,
    topicIds: const [myCardsTopicId],
    english: back.trim(),
    front: front.trim(),
  );

  static UserFreeDraft of(FreeCard f) =>
      UserFreeDraft(front: f.front, back: f.back);
}
