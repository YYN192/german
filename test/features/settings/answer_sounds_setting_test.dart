import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';

void main() {
  test('Given settings saved before answer sounds existed, then sounds are '
      'on; a saved choice round-trips', () {
    expect(Settings.fromMap(const {'newItemsPerDay': 12}).answerSounds, isTrue);
    const off = Settings(answerSounds: false);
    expect(Settings.fromMap(off.toMap()), off);
  });
}
