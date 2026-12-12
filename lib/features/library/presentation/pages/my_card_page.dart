import 'dart:async';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/umlaut_key_row.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/entities/user_card.dart';
import 'package:stufe/features/library/presentation/cubit/my_card_cubit.dart';

enum _Kind { noun, flashcard }

/// "＋ My card" (§6.6): a noun with article and plural, or a free
/// front/back card. They are studied like course items.
class MyCardPage extends StatefulWidget {
  const MyCardPage({this.initial, super.key});

  /// The card being edited, if any.
  final ContentItem? initial;

  @override
  State<MyCardPage> createState() => _MyCardPageState();
}

class _MyCardPageState extends State<MyCardPage> {
  late _Kind _kind = widget.initial is FreeCard ? _Kind.flashcard : _Kind.noun;
  Gender? _gender;
  bool _pluralOnly = false;

  final _singular = TextEditingController();
  final _plural = TextEditingController();
  final _english = TextEditingController();
  final _exampleDe = TextEditingController();
  final _exampleEn = TextEditingController();
  final _front = TextEditingController();
  final _back = TextEditingController();

  /// German fields: the key row types into whichever has focus.
  late final Map<FocusNode, TextEditingController> _german = {
    FocusNode(): _singular,
    FocusNode(): _plural,
    FocusNode(): _exampleDe,
    FocusNode(): _front,
  };
  FocusNode? _focused;

  /// The form as it opened; Back asks before throwing changes away.
  late final Object _opened;
  bool _changed = false;

  // A record of values compares by content (a List inside would not).
  Object get _snapshot =>
      (_kind, _gender, _pluralOnly, _texts.map((c) => c.text).join('\u0000'));

  List<TextEditingController> get _texts => [
    _singular,
    _plural,
    _english,
    _exampleDe,
    _exampleEn,
    _front,
    _back,
  ];

  /// Call after any change; rebuilds only when "changed" flips.
  void _checkChanged() {
    final changed = _snapshot != _opened;
    if (changed != _changed) {
      setState(() => _changed = changed);
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.discardCardTitle),
        content: const Text(S.discardCardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.keepEditing),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.discard),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) {
      Navigator.of(context).pop();
    }
  }

  FocusNode _nodeOf(TextEditingController c) =>
      _german.entries.firstWhere((e) => e.value == c).key;

  @override
  void initState() {
    super.initState();
    for (final node in _german.keys) {
      node.addListener(() {
        if (node.hasFocus && _focused != node) {
          setState(() => _focused = node);
        }
      });
    }
    switch (widget.initial) {
      case final Noun n:
        final d = UserNounDraft.of(n);
        _gender = d.gender;
        _pluralOnly = d.pluralOnly;
        _singular.text = d.singular;
        _plural.text = d.plural;
        _english.text = d.english;
        _exampleDe.text = d.exampleDe;
        _exampleEn.text = d.exampleEn;
      case final FreeCard f:
        _front.text = f.front;
        _back.text = f.back;
      default:
        break;
    }
    _opened = _snapshot;
    for (final c in _texts) {
      c.addListener(_checkChanged);
    }
  }

  @override
  void dispose() {
    for (final c in _texts) {
      c.dispose();
    }
    for (final n in _german.keys) {
      n.dispose();
    }
    super.dispose();
  }

  UserCardDraft get _draft => switch (_kind) {
    _Kind.noun => UserNounDraft(
      gender: _gender,
      pluralOnly: _pluralOnly,
      singular: _singular.text,
      plural: _pluralOnly ? '' : _plural.text,
      english: _english.text,
      exampleDe: _exampleDe.text,
      exampleEn: _exampleEn.text,
    ),
    _Kind.flashcard => UserFreeDraft(front: _front.text, back: _back.text),
  };

  Widget _field(
    TextEditingController c,
    String label, {
    String? error,
    String? helper,
    bool german = false,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: StufeTokens.md),
    // A field that needs fixing shakes once as its message appears.
    child: ShakeWhen(
      active: error != null,
      child: TextField(
        controller: c,
        focusNode: german ? _nodeOf(c) : null,
        // German input uses the German body style; cursor and keyboard
        // behaviour are unchanged.
        style: german ? context.stufeText.body : null,
        autocorrect: !german,
        enableSuggestions: !german,
        minLines: 1,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          helperText: helper,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return BlocConsumer<MyCardCubit, MyCardState>(
      listenWhen: (a, b) =>
          b.saved != null && a.saved == null ||
          b.failure != a.failure ||
          b.errors.isNotEmpty && b.errors != a.errors,
      listener: (context, state) {
        if (state.errors.isNotEmpty && state.saved == null) {
          // Felt as well as seen, like a wrong answer.
          unawaited(HapticFeedback.errorNotification());
          return;
        }
        if (state.failure case final f?) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(f)));
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              editing ? 'Saved.' : 'Added. It comes up in your next session.',
            ),
          ),
        );
        Navigator.of(context).pop(state.saved);
      },
      builder: (context, state) {
        final e = state.errors;
        final tt = Theme.of(context).textTheme;
        final focused = _focused;
        // Saving pops with Navigator.pop, which a PopScope does not stop.
        return PopScope(
          canPop: !_changed,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              unawaited(_confirmDiscard());
            }
          },
          child: Scaffold(
            appBar: AppBar(title: Text(editing ? 'Edit my card' : 'New card')),
            body: ListView(
              padding: const EdgeInsets.all(StufeTokens.lg),
              children: [
                if (!editing) ...[
                  SegmentedButton<_Kind>(
                    segments: const [
                      ButtonSegment(
                        value: _Kind.noun,
                        label: Text('Noun'),
                        icon: Icon(Icons.label_outline),
                      ),
                      ButtonSegment(
                        value: _Kind.flashcard,
                        label: Text('Flashcard'),
                        icon: Icon(Icons.style_outlined),
                      ),
                    ],
                    selected: {_kind},
                    onSelectionChanged: (v) {
                      setState(() => _kind = v.first);
                      _checkChanged();
                    },
                  ),
                  const SizedBox(height: StufeTokens.lg),
                ],
                if (_kind == _Kind.noun) ...[
                  Text('Article', style: tt.labelSmall),
                  const SizedBox(height: StufeTokens.xs),
                  Wrap(
                    spacing: StufeTokens.sm,
                    runSpacing: StufeTokens.xs,
                    children: [
                      for (final g in Gender.values)
                        ChoiceChip(
                          label: GenderBadge(
                            gender: g,
                            size: GenderBadgeSize.small,
                          ),
                          showCheckmark: false,
                          selected: !_pluralOnly && _gender == g,
                          onSelected: (_) {
                            setState(() {
                              _gender = g;
                              _pluralOnly = false;
                            });
                            _checkChanged();
                          },
                        ),
                      ChoiceChip(
                        label: const Text('plural only'),
                        showCheckmark: false,
                        selected: _pluralOnly,
                        onSelected: (_) {
                          setState(() {
                            _pluralOnly = true;
                            _gender = null;
                          });
                          _checkChanged();
                        },
                      ),
                    ],
                  ),
                  if (e['gender'] case final err?)
                    Padding(
                      padding: const EdgeInsets.only(top: StufeTokens.xs),
                      child: Text(
                        err,
                        style: tt.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: StufeTokens.lg),
                  _field(
                    _singular,
                    _pluralOnly
                        ? 'Noun (it only exists in the plural)'
                        : 'Noun',
                    error: e['singular'],
                    helper: 'Without the article, with a capital: Zug',
                    german: true,
                  ),
                  if (!_pluralOnly)
                    _field(
                      _plural,
                      'Plural (optional)',
                      error: e['plural'],
                      helper: 'Leave empty if it has no plural: Züge',
                      german: true,
                    ),
                  _field(_english, 'Meaning in English', error: e['english']),
                  Text('Example (optional)', style: tt.labelSmall),
                  const SizedBox(height: StufeTokens.sm),
                  _field(
                    _exampleDe,
                    'German sentence',
                    error: e['exampleDe'],
                    german: true,
                    maxLines: 3,
                  ),
                  _field(
                    _exampleEn,
                    'English sentence',
                    error: e['exampleEn'],
                    maxLines: 3,
                  ),
                ] else ...[
                  _field(
                    _front,
                    'Front (German)',
                    error: e['front'],
                    german: true,
                    maxLines: 3,
                  ),
                  _field(_back, 'Back', error: e['back'], maxLines: 3),
                  Text(
                    'Flashcards are practised by recalling the back and '
                    'grading yourself.',
                    style: tt.bodySmall,
                  ),
                ],
                const SizedBox(height: StufeTokens.xl),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  StufeTokens.lg,
                  0,
                  StufeTokens.lg,
                  StufeTokens.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (focused != null && focused.hasFocus)
                      Padding(
                        padding: const EdgeInsets.only(bottom: StufeTokens.sm),
                        child: UmlautKeyRow(
                          controller: _german[focused]!,
                          focusNode: focused,
                        ),
                      ),
                    FilledButton(
                      onPressed: state.saving
                          ? null
                          : () => context.read<MyCardCubit>().save(_draft),
                      child: Text(editing ? 'Save' : 'Add card'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
