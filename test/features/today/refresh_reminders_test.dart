import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/today/domain/usecases/refresh_reminders.dart';

import '../../helpers/fakes.dart';

void main() {
  test('Given the reminder off, then every reminder is cancelled', () async {
    final app = await setUpApp(now: DateTime(2026, 10, 6, 12).toUtc());
    await sl<RefreshReminders>()();
    expect(app.reminders.scheduled, isEmpty);
  });

  test('Given the reminder on in a fresh install, then a week of honest '
      'reminders about new material, no streak wording', () async {
    final app = await setUpApp(now: DateTime(2026, 10, 6, 12).toUtc());
    await sl<SettingsCubit>().update((s) => s.copyWith(reminderEnabled: true));
    await sl<RefreshReminders>()();
    expect(app.reminders.scheduled, hasLength(7));
    for (final r in app.reminders.scheduled) {
      expect(r.body, startsWith('New material is ready. About '));
      expect(r.body.toLowerCase(), isNot(contains('streak')));
    }
  });
}
