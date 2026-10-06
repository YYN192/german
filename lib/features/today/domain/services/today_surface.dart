/// The German on Today's header (TODAY_DECISION.md → Teaching on the
/// surface): the date and greeting turn German only once the learner has
/// been introduced to their words. Every German word comes from content.
library;

import 'package:equatable/equatable.dart';

import 'package:stufe/features/content/domain/entities/course.dart';

/// Which greeting the time of day calls for. [late] is always English.
enum GreetingSlot { morning, day, evening, late }

GreetingSlot greetingSlot(DateTime local) {
  final h = local.hour;
  if (h >= 22 || h < 5) {
    return GreetingSlot.late;
  }
  if (h < 11) {
    return GreetingSlot.morning;
  }
  return h < 17 ? GreetingSlot.day : GreetingSlot.evening;
}

final class SurfaceText extends Equatable {
  const SurfaceText({required this.slot, this.germanDate, this.germanGreeting});

  final GreetingSlot slot;

  /// "Dienstag, 6. Oktober", or null (show the English date).
  final String? germanDate;

  /// "Guten Abend!", or null (show the English greeting).
  final String? germanGreeting;

  bool get anyGerman => germanDate != null || germanGreeting != null;

  @override
  List<Object?> get props => [slot, germanDate, germanGreeting];
}

/// [lemmaOf] returns an item's German form (a noun's lemma), or null.
SurfaceText surfaceText({
  required DateTime local,
  required TodaySurface? surface,
  required Set<String> introduced,
  required String? Function(String itemId) lemmaOf,
}) {
  final slot = greetingSlot(local);
  if (surface == null) {
    return SurfaceText(slot: slot);
  }
  String? date;
  final dayId = surface.weekdayItemIds[local.weekday - 1];
  final monthId = surface.monthItemIds[local.month - 1];
  if (introduced.contains(dayId) && introduced.contains(monthId)) {
    final day = lemmaOf(dayId);
    final month = lemmaOf(monthId);
    if (day != null && month != null) {
      date = '$day, ${local.day}. $month';
    }
  }
  String? greeting;
  if (slot != GreetingSlot.late) {
    final minute = local.hour * 60 + local.minute;
    for (final g in surface.greetings) {
      if (minute >= g.fromMinute &&
          minute < g.toMinute &&
          g.requires.every(introduced.contains)) {
        greeting = g.german;
        break;
      }
    }
  }
  return SurfaceText(slot: slot, germanDate: date, germanGreeting: greeting);
}
