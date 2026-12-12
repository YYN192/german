import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/text/text_helpers.dart';

void main() {
  test('Given a headline, when balanceTail runs, then the last two words '
      'are joined by a no-break space', () {
    expect(
      balanceTail('You’ve done 1 today. 10 to go.'),
      'You’ve done 1 today. 10 to go.',
    );
    expect(balanceTail('Single'), 'Single');
  });

  test('Given a number and its label, when nb runs, then a no-break space '
      'binds them either way round', () {
    expect(nb('10 XP'), '10 XP');
    expect(nb('Step 1 of 19'), 'Step 1 of 19');
    expect(nb('no numbers here'), 'no numbers here');
  });

  test('Given a German word, when germanQuoted runs, then it gets „ “', () {
    expect(germanQuoted('Abend'), '„Abend“');
  });
}
