import 'package:equatable/equatable.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_message.dart';

/// The error codes of `docs/contracts/tutor-chat.md`, with the HTTP
/// status the server sends each with.
enum TutorErrorCode {
  tutorOff('tutor_off', 503),
  noAccount('no_account', 401),
  notAllowed('not_allowed', 403),
  noAccess('no_access', 403),
  invalidRequest('invalid_request', 400),
  limitReached('limit_reached', 429),
  flagged('flagged', 422),
  modelRefused('model_refused', 422),
  modelOverloaded('model_overloaded', 503),

  /// App only: the response matched nothing in the contract (a proxy's
  /// error page, an unknown code). The server never sends it.
  unexpectedResponse('unexpected_response', null);

  const TutorErrorCode(this.wire, this.status);

  final String wire;
  final int? status;

  static TutorErrorCode? fromWire(Object? wire) =>
      values.where((c) => c.wire == wire).firstOrNull;
}

extension TutorFailureCode on TutorFailure {
  TutorErrorCode get error =>
      TutorErrorCode.fromWire(code) ?? TutorErrorCode.unexpectedResponse;
}

/// The tutor's answer to one message.
final class TutorReply extends Equatable {
  const TutorReply({required this.text, required this.remainingToday});

  final String text;

  /// Messages the learner can still send today, after this one; null
  /// when the account has no limit (jury accounts).
  final int? remainingToday;

  /// Reads a response. A `200` becomes the reply; a known error becomes
  /// a [TutorFailure] with its detail (the field for `invalid_request`,
  /// `day` or `month` for `limit_reached`); anything else is
  /// `unexpected_response`. Extra keys are ignored, so the server can add
  /// one without breaking older apps.
  static Result<TutorReply> parse(int status, Object? body) {
    const unexpected = Err<TutorReply>(TutorFailure('unexpected_response', ''));
    if (body is! Map<String, Object?>) return unexpected;
    if (status == 200) {
      final text = body['reply'];
      final left = body['remainingToday'];
      // 12.0 counts as 12, like the request's numbers.
      final validLeft =
          left == null || (left is num && left % 1 == 0 && left >= 0);
      if (text is! String ||
          isBlankTutorText(text) ||
          text.length > TutorLimits.assistantChars ||
          !body.containsKey('remainingToday') ||
          !validLeft) {
        return unexpected;
      }
      return Ok(
        TutorReply(text: text, remainingToday: (left as num?)?.toInt()),
      );
    }
    final code = TutorErrorCode.fromWire(body['error']);
    if (code == null || code.status != status) return unexpected;
    final detail = switch (code) {
      TutorErrorCode.invalidRequest => body['field'],
      TutorErrorCode.limitReached => body['period'],
      _ => '',
    };
    final validDetail = switch (code) {
      TutorErrorCode.invalidRequest => detail is String,
      TutorErrorCode.limitReached => detail == 'day' || detail == 'month',
      _ => true,
    };
    if (!validDetail) return unexpected;
    return Err(TutorFailure(code.wire, detail as String));
  }

  @override
  List<Object?> get props => [text, remainingToday];
}
