// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:stufe/core/theme/stufe_type.dart';

/// Renders the guide's light markup: `**bold**` and `*italic*`.
List<InlineSpan> parseMarkup(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  final pattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
  var last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start), style: base));
    }
    if (m.group(1) != null) {
      spans.add(
        TextSpan(
          text: m.group(1),
          style: base.copyWith(fontWeight: FontWeight.w600),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          text: m.group(2),
          style: base.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }
    last = m.end;
  }
  if (last < text.length) {
    spans.add(TextSpan(text: text.substring(last), style: base));
  }
  return spans;
}

/// Plain text with the markup removed (for semantics and word counts).
String stripMarkup(String text) => text.replaceAll('*', '');

class MarkupText extends StatelessWidget {
  const MarkupText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    return Text.rich(
      TextSpan(children: parseMarkup(text, base)),
      semanticsLabel: stripMarkup(text),
    );
  }
}

/// German inside a [mixedLabel].
final class De {
  const De(this.text);
  final String text;
}

/// A TalkBack label of English strings and [De] parts, the German ones
/// marked so TalkBack reads them with a German voice (#10). Use it where a
/// `Semantics` label replaces German text.
AttributedString mixedLabel(List<Object> parts) {
  final b = StringBuffer();
  final attributes = <StringAttribute>[];
  for (final p in parts) {
    final (text, german) = p is De ? (p.text, true) : (p as String, false);
    if (german && text.isNotEmpty) {
      attributes.add(
        LocaleStringAttribute(
          range: TextRange(start: b.length, end: b.length + text.length),
          locale: GermanText.german,
        ),
      );
    }
    b.write(text);
  }
  return AttributedString(b.toString(), attributes: attributes);
}

/// The German roles of `StufeText`.
enum GermanRole { hero, headword, word, lemma, body, small }

/// German text. Every German string in the app goes through this widget:
/// it sets the serif family (the "German rule", docs/research/TYPOGRAPHY.md)
/// and the locale, so TalkBack uses a German voice (§10).
///
/// With [role] the style comes from `StufeText`. Without it the family is
/// derived from the passed style: 28sp and up use the display cut, the rest
/// the text cut. Size, colour and height are kept.
class GermanText extends StatelessWidget {
  static const german = Locale('de');

  const GermanText(
    this.text, {
    this.style,
    this.role,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final GermanRole? role;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  /// The style a German string gets in [context].
  static TextStyle resolve(
    BuildContext context, {
    TextStyle? style,
    GermanRole? role,
  }) {
    if (role != null) {
      final t = context.stufeText;
      final base = switch (role) {
        GermanRole.hero => t.hero,
        GermanRole.headword => t.headword,
        GermanRole.word => t.word,
        GermanRole.lemma => t.lemma,
        GermanRole.body => t.body,
        GermanRole.small => t.small,
      };
      return style == null ? base : base.merge(style);
    }
    final merged = DefaultTextStyle.of(context).style.merge(style);
    final size = merged.fontSize ?? 14;
    final w = merged.fontWeight?.value ?? 400;
    final display = size >= 28;
    return (style ?? const TextStyle()).copyWith(
      fontFamily: display ? StufeFonts.serifDisplay : StufeFonts.serifText,
      fontWeight: display
          ? (w <= 500 ? FontWeight.w500 : FontWeight.w600)
          : (w >= 600 ? FontWeight.w600 : FontWeight.w400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final big = role == GermanRole.hero || role == GermanRole.headword;
    // The span's locale is what reaches TalkBack (a LocaleSpan on
    // Android); Text.locale only picks glyphs (#10).
    return Text.rich(
      TextSpan(text: text, locale: german),
      locale: german,
      style: resolve(context, style: style, role: role),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      // Display sizes stop growing at 1.3x so they stay on one screen.
      textScaler: big
          ? MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3)
          : null,
    );
  }
}
