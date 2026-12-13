import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';
import 'package:stufe/features/tutor/domain/repositories/learner_profile_source.dart';

/// Returns a fixed profile; by default every field is unknown.
final class FakeLearnerProfileSource implements LearnerProfileSource {
  const FakeLearnerProfileSource([this.profile = LearnerProfile.unknown]);

  final LearnerProfile profile;

  @override
  Future<Result<LearnerProfile>> load() async => Ok(profile);
}
