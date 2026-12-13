import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_reply.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_request.dart';
import 'package:stufe/features/tutor/domain/repositories/tutor_repository.dart';

/// A tutor without a server or a model, for tests and the test mode that
/// runs with no personal keys. It follows the server's order of checks
/// (`docs/contracts/tutor-chat.md`), keeps a daily count and answers
/// with [reply].
final class InMemoryTutorRepository implements TutorRepository {
  // No default reply: text the learner sees lives in lib/core/l10n/.
  InMemoryTutorRepository({required this.reply, this.dailyLimit});

  /// Null means no limit, like a jury account.
  final int? dailyLimit;
  final String reply;

  /// Every request that used one of the day's messages, oldest first:
  /// the replies and the `flagged` ones.
  final List<TutorRequest> sent = [];

  /// Returned once by the next [send], at the step where the server
  /// would return it: `flagged`, `model_refused` and `model_overloaded`
  /// after the request check and the limit, every other code before.
  TutorFailure? failNext;

  static const _afterLimit = {
    TutorErrorCode.flagged,
    TutorErrorCode.modelRefused,
    TutorErrorCode.modelOverloaded,
  };

  @override
  Future<Result<TutorReply>> send(TutorRequest request) async {
    final failure = failNext;
    if (failure != null && !_afterLimit.contains(failure.error)) {
      failNext = null;
      return Err(failure);
    }
    final checked = TutorRequest.parse(request.toJson());
    if (checked is Err<TutorRequest>) return Err(checked.failure);
    final limit = dailyLimit;
    if (limit != null && sent.length >= limit) {
      return Err(TutorFailure(TutorErrorCode.limitReached.wire, 'day'));
    }
    if (failure != null) {
      failNext = null;
      // Moderation has already run on a flagged message, so it counts.
      if (failure.error == TutorErrorCode.flagged) sent.add(request);
      return Err(failure);
    }
    sent.add(request);
    return Ok(
      TutorReply(
        text: reply,
        remainingToday: limit == null ? null : limit - sent.length,
      ),
    );
  }
}
