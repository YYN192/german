import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_reply.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_request.dart';

/// Sends one message to the `tutor-chat` function
/// (`docs/contracts/tutor-chat.md`).
abstract interface class TutorRepository {
  /// The tutor's reply, or a [TutorFailure] with the contract's error
  /// code. Never throws.
  Future<Result<TutorReply>> send(TutorRequest request);
}
