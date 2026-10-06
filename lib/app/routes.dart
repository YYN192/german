/// Route paths in one place.
abstract final class Routes {
  static const today = '/today';
  static const learn = '/learn';
  static const library = '/library';
  static const progress = '/progress';
  static const settings = '/settings';
  static const tables = '/library/tables';
  static const soundLab = '/library/soundlab';
  static const myCard = '/library/new-card';
  static const debugContent = '/settings/debug/content';
  static const debugGlyphs = '/settings/debug/glyphs';
  static const about = '/settings/about';

  static String session({
    String kind = 'general',
    String? topic,
    int? limit,
    List<String> items = const [],
  }) => Uri(
    path: '/session',
    queryParameters: {
      'kind': kind,
      'topic': ?topic,
      if (limit != null) 'limit': '$limit',
      if (items.isNotEmpty) 'items': items.join(','),
    },
  ).toString();

  static String topic(String id) => '/learn/topic/$id';

  static String guide(String id) => '/learn/topic/$id/guide';

  static String word(String id) => '/library/word/$id';

  static String editCard(String id) => '/library/card/$id/edit';
}
