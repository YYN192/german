import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'package:stufe/features/backup/domain/services/backup_files.dart';

/// Share sheet (`share_plus`) and the system save/open dialogs
/// (`file_picker`), as §6.5 asks. No network access is involved.
final class PlatformBackupFiles implements BackupFiles {
  const PlatformBackupFiles();

  static const _mime = 'application/json';

  Uint8List _bytes(String s) => Uint8List.fromList(utf8.encode(s));

  @override
  Future<void> share(String fileName, String contents) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(_bytes(contents), mimeType: _mime, name: fileName),
        ],
        fileNameOverrides: [fileName],
        subject: fileName,
      ),
    );
  }

  @override
  Future<bool> saveToDevice(String fileName, String contents) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: _bytes(contents),
      mimeType: _mime,
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    return uri != null;
  }

  @override
  Future<String?> pick() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) {
      return null;
    }
    return utf8.decode(await files.single.readAsBytes(), allowMalformed: true);
  }
}
