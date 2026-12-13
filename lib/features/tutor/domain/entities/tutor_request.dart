import 'package:equatable/equatable.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_context.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_message.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_reply.dart';

/// The caps of `docs/contracts/tutor-chat.md`. Starting values; the
/// contract, its fixtures and these change together.
abstract final class TutorLimits {
  static const version = 1;
  static const learnerMessages = 20;
  static const userChars = 600;
  static const assistantChars = 2000;
  static const recentTopics = 5;
  static const missed = 20;
  static const lemmaChars = 40;
  static const minMinutesPerDay = 5;
  static const maxMinutesPerDay = 60;
}

/// One message to the tutor: the whole chat so far, ending with the new
/// learner message, plus the context. The server stores no chat text, so
/// the app sends the history every time.
final class TutorRequest extends Equatable {
  const TutorRequest({
    required this.chatId,
    required this.context,
    required this.messages,
  });

  /// A random lower-case UUID v4; "New chat" makes a new one.
  final String chatId;
  final TutorContext context;
  final List<TutorMessage> messages;

  /// Reads and checks a request body against every rule of the contract,
  /// exactly as the server does. Anything else is an `invalid_request`
  /// failure whose message is the path of the first field that breaks a
  /// rule.
  static Result<TutorRequest> parse(Object? json) {
    try {
      return Ok(_request(json));
    } on _Invalid catch (e) {
      return Err(TutorFailure(TutorErrorCode.invalidRequest.wire, e.field));
    }
  }

  /// The request body. Unknown fields are left out, never sent as null.
  Map<String, Object?> toJson() {
    final p = context.profile;
    return {
      'version': TutorLimits.version,
      'chatId': chatId,
      'context': {
        'track': ?p.track?.name,
        'goal': ?p.goal?.name,
        'reason': ?p.reason?.name,
        'examMonth': ?p.examMonth,
        'level': ?p.level?.wire,
        'minutesPerDay': ?p.minutesPerDay,
        'uiLanguage': ?context.uiLanguage?.name,
        'currentTopic': ?context.currentTopic,
        if (context.recentTopics.isNotEmpty)
          'recentTopics': context.recentTopics,
        if (context.missed.isNotEmpty)
          'missed': [
            for (final m in context.missed)
              {'itemId': m.itemId, 'lemma': m.lemma, 'kind': m.kind.wire},
          ],
      },
      'messages': [
        for (final m in messages) {'role': m.role.name, 'text': m.text},
      ],
    };
  }

  @override
  List<Object?> get props => [chatId, context, messages];
}

final class _Invalid implements Exception {
  const _Invalid(this.field);
  final String field;
}

Never _bad(String field) => throw _Invalid(field);

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);
final _month = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');
final _topicId = RegExp(r'^[a-z0-9_]{1,40}$');
final _itemId = RegExp(r'^[a-z0-9][a-z0-9_-]{0,39}$');
// An explicit class, not \p{L}, so Dart and the Deno server agree.
final _lemma = RegExp(r'^[A-Za-zÄÖÜäöüß]+(?:[ -][A-Za-zÄÖÜäöüß]+)*$');

Map<String, Object?> _object(Object? v, String field, Set<String> keys) {
  if (v is! Map<String, Object?>) _bad(field);
  final prefix = field.isEmpty ? '' : '$field.';
  for (final key in v.keys) {
    if (!keys.contains(key)) _bad('$prefix$key');
  }
  return v;
}

List<Object?> _list(Object? v, String field, int max) =>
    v is List<Object?> && v.length <= max ? v : _bad(field);

String _matching(Object? v, String field, RegExp pattern) =>
    v is String && pattern.hasMatch(v) ? v : _bad(field);

E _oneOf<E>(List<E> values, String Function(E) wire, Object? v, String f) =>
    values.firstWhere((e) => wire(e) == v, orElse: () => _bad(f));

/// Absent is unknown; a present key must hold a valid value, never null.
T? _optional<T>(
  Map<String, Object?> m,
  String key,
  T Function(Object? v, String field) read,
) => m.containsKey(key) ? read(m[key], 'context.$key') : null;

TutorRequest _request(Object? json) {
  final m = _object(json, '', {'version', 'chatId', 'context', 'messages'});
  if (m['version'] != TutorLimits.version) _bad('version');
  return TutorRequest(
    chatId: _matching(m['chatId'], 'chatId', _uuidV4),
    context: _context(m['context']),
    messages: _messages(m['messages']),
  );
}

TutorContext _context(Object? json) {
  final m = _object(json, 'context', {
    'track',
    'goal',
    'reason',
    'examMonth',
    'level',
    'minutesPerDay',
    'uiLanguage',
    'currentTopic',
    'recentTopics',
    'missed',
  });
  return TutorContext(
    profile: LearnerProfile(
      track: _optional(
        m,
        'track',
        (v, f) => _oneOf(TutorTrack.values, (e) => e.name, v, f),
      ),
      goal: _optional(
        m,
        'goal',
        (v, f) => _oneOf(LearnerGoal.values, (e) => e.name, v, f),
      ),
      reason: _optional(
        m,
        'reason',
        (v, f) => _oneOf(LearnerReason.values, (e) => e.name, v, f),
      ),
      examMonth: _optional(m, 'examMonth', (v, f) => _matching(v, f, _month)),
      level: _optional(
        m,
        'level',
        (v, f) => _oneOf(CefrLevel.values, (e) => e.wire, v, f),
      ),
      minutesPerDay: _optional(
        m,
        'minutesPerDay',
        (v, f) =>
            v is int &&
                v >= TutorLimits.minMinutesPerDay &&
                v <= TutorLimits.maxMinutesPerDay
            ? v
            : _bad(f),
      ),
    ),
    uiLanguage: _optional(
      m,
      'uiLanguage',
      (v, f) => _oneOf(UiLanguage.values, (e) => e.name, v, f),
    ),
    currentTopic: _optional(
      m,
      'currentTopic',
      (v, f) => _matching(v, f, _topicId),
    ),
    recentTopics:
        _optional(m, 'recentTopics', (v, f) {
          final list = _list(v, f, TutorLimits.recentTopics);
          return [
            for (final (i, t) in list.indexed) _matching(t, '$f[$i]', _topicId),
          ];
        }) ??
        const [],
    missed:
        _optional(m, 'missed', (v, f) {
          final list = _list(v, f, TutorLimits.missed);
          return [for (final (i, e) in list.indexed) _missed(e, '$f[$i]')];
        }) ??
        const [],
  );
}

MissedItem _missed(Object? json, String field) {
  final m = _object(json, field, {'itemId', 'lemma', 'kind'});
  final itemId = _matching(m['itemId'], '$field.itemId', _itemId);
  // Own cards hold the learner's own text: never a course word.
  if (itemId.startsWith('user-')) _bad('$field.itemId');
  final lemma = _matching(m['lemma'], '$field.lemma', _lemma);
  if (lemma.length > TutorLimits.lemmaChars) _bad('$field.lemma');
  return MissedItem(
    itemId: itemId,
    lemma: lemma,
    kind: _oneOf(MistakeKind.values, (e) => e.wire, m['kind'], '$field.kind'),
  );
}

List<TutorMessage> _messages(Object? json) {
  if (json is! List<Object?> || json.isEmpty) _bad('messages');
  final messages = <TutorMessage>[];
  for (final (i, e) in json.indexed) {
    final field = 'messages[$i]';
    final m = _object(e, field, {'role', 'text'});
    final role = _oneOf(
      TutorRole.values,
      (r) => r.name,
      m['role'],
      '$field.role',
    );
    // Roles alternate and the chat starts with the learner.
    if (role != (i.isEven ? TutorRole.user : TutorRole.assistant)) {
      _bad('$field.role');
    }
    final text = m['text'];
    final max = role == TutorRole.user
        ? TutorLimits.userChars
        : TutorLimits.assistantChars;
    if (text is! String || text.trim().isEmpty || text.length > max) {
      _bad('$field.text');
    }
    messages.add(TutorMessage(role, text));
  }
  if (messages.last.role != TutorRole.user) {
    _bad('messages[${messages.length - 1}].role');
  }
  final learner = messages.where((m) => m.role == TutorRole.user).length;
  if (learner > TutorLimits.learnerMessages) _bad('messages');
  return messages;
}
