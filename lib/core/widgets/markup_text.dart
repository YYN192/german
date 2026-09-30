import 'package:flutter/material.dart';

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
          style: base.copyWith(fontWeight: FontWeight.w700),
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

/// German text: sets the locale so TalkBack uses a German voice (§10).
class GermanText extends StatelessWidget {
  const GermanText(
    this.text, {
    this.style,
    this.textAlign,
    this.maxLines,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text,
    locale: const Locale('de'),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
  );
}
