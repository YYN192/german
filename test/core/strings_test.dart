import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';

void main() {
  test('Given a count of 1, then the noun is singular; given 0 or more '
      'than 1, then it is plural', () {
    expect(S.libraryCount(1), '1 entry');
    expect(S.libraryCount(0), '0 entries');
    expect(S.libraryCount(392), '392 entries');
    expect(S.plural(1, 'card'), 'card');
    expect(S.plural(2, 'card'), 'cards');
    expect(S.todaySummary(1, 7, 3), startsWith('1 review due'));
    expect(S.todaySummary(3, 7, 3), startsWith('3 reviews due'));
  });
}
