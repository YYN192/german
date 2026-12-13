import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_reply.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_request.dart';
import 'package:stufe/features/tutor/domain/repositories/tutor_repository.dart';

/// A tutor without a server or a model, for tests and the test mode that
/// runs with no personal keys. It checks each request like the server,
/// keeps a daily count and answers with [reply].
final class InMemoryTutorRepository implements TutorRepository {
  // No default reply: text the learner sees lives in lib/core/l10n/.
  InMemoryTutorRepository({required this.reply, this.dailyLimit});

  /// Null means no limit, like a jury account.
  final int? dailyLimit;
  final String reply;

  /// Every request that passed the checks, oldest first.
  final List<TutorRequest> sent = [];

  /// Returned once by the next [send] instead of a reply, after the
  /// request checks.
  TutorFailure? failNext;

  @override
  Future<Result<TutorReply>> send(TutorRequest request) async {
    final checked = TutorRequest.parse(request.toJson());
    if (checked is Err<TutorRequest>) return Err(checked.failure);
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      return Err(failure);
    }
    final limit = dailyLimit;
    if (limit != null && sent.length >= limit) {
      return Err(TutorFailure(TutorErrorCode.limitReached.wire, 'day'));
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
