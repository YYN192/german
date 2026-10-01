import 'package:flutter/widgets.dart';

/// Edge to edge (Android 15+): a page pushed over the tabs scrolls behind
/// the system navigation bar. Flutter adds that inset to a scroll view only
/// when it has no padding of its own, so padded lists add it themselves,
/// or their last row ends under the bar.
extension BottomInset on EdgeInsets {
  EdgeInsets withBottomInset(BuildContext context) =>
      copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
