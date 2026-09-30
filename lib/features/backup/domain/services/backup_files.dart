/// Platform file access for backups (share sheet, save dialog, picker).
/// Behind an interface so the flows can be tested without plugins.
abstract interface class BackupFiles {
  /// Offers the file through the share sheet.
  Future<void> share(String fileName, String contents);

  /// Opens the system save dialog; false when the learner cancelled.
  Future<bool> saveToDevice(String fileName, String contents);

  /// Lets the learner pick a backup file; null when cancelled.
  Future<String?> pick();
}
