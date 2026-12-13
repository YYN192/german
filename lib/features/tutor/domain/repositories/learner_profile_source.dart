import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';

/// Where the tutor gets the learner's onboarding answers. Onboarding is
/// not built yet: until it is, the app uses [FakeLearnerProfileSource],
/// which knows nothing.
abstract interface class LearnerProfileSource {
  Future<Result<LearnerProfile>> load();
}
