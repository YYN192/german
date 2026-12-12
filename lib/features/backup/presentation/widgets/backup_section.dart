// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';
import 'package:stufe/features/backup/presentation/cubit/backup_cubit.dart';

/// "Your data" in Settings: export, import and reset (§3.6, §6.5).
class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  static String summaryText(BackupSummary s, {required String contentVersion}) {
    final n = NumberFormat.decimalPattern('en_US');
    final when = DateFormat.yMMMd().add_Hm().format(s.exportedAt.toLocal());
    final parts = [
      '${n.format(s.cards)} ${S.plural(s.cards, 'card')}, '
          '${n.format(s.reviews)} ${S.plural(s.reviews, 'review')}',
      if (s.notes > 0)
        '${n.format(s.notes)} ${S.plural(s.notes, 'memory hook')}',
      if (s.userItems > 0)
        '${n.format(s.userItems)} of your own '
            '${S.plural(s.userItems, 'card')}',
    ];
    final other =
        s.contentVersion.isNotEmpty && s.contentVersion != contentVersion
        ? '\n\nIt was made with course version ${s.contentVersion} '
              '(this app has $contentVersion). Cards for words that no '
              'longer exist are paused, not deleted.'
        : '';
    return 'Backup from $when: ${parts.join(', ')}.\n\n'
        'Replace your current progress with it? This cannot be undone.'
        '$other';
  }

  Future<void> _confirmImport(
    BuildContext context,
    BackupDocument doc,
    String contentVersion,
  ) async {
    final cubit = context.read<BackupCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import backup?'),
        content: Text(summaryText(doc.summary, contentVersion: contentVersion)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace progress'),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await cubit.confirmImport();
    } else {
      cubit.cancelImport();
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final first = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'Every review, schedule and memory hook will be deleted. '
          'Your settings and your own cards stay. '
          'Consider exporting a backup first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (!(first ?? false) || !context.mounted) {
      return;
    }
    final second = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Are you sure?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep my progress'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (second ?? false) {
      await cubit.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BackupCubit, BackupState>(
      listener: (context, state) async {
        switch (state) {
          case BackupState(status: BackupStatus.preview, :final preview?):
            await _confirmImport(
              context,
              preview,
              context.read<BackupCubit>().contentVersion,
            );
          case BackupState(
            status: BackupStatus.done || BackupStatus.failed,
            :final message?,
          ):
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          default:
            break;
        }
      },
      builder: (context, state) {
        final cubit = context.read<BackupCubit>();
        final busy = state.status == BackupStatus.working;
        return Column(
          children: [
            if (busy) const LinearProgressIndicator(),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('Export backup'),
              subtitle: const Text('Share the file to Files, Drive or e-mail.'),
              enabled: !busy,
              onTap: cubit.share,
            ),
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: const Text('Save backup to device'),
              enabled: !busy,
              onTap: cubit.saveToDevice,
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Import backup'),
              subtitle: const Text('Replaces your current progress.'),
              enabled: !busy,
              onTap: cubit.pickForImport,
            ),
            ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Reset progress'),
              enabled: !busy,
              onTap: () => _confirmReset(context),
            ),
          ],
        );
      },
    );
  }
}
