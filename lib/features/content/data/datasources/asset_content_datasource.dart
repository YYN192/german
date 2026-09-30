import 'package:flutter/services.dart';

/// Reads raw content files (paths relative to `assets/content/`).
abstract interface class ContentDataSource {
  Future<String> read(String path);
}

/// Reads the bundled JSON assets.
final class AssetContentDataSource implements ContentDataSource {
  AssetContentDataSource({AssetBundle? bundle, this.root = 'assets/content/'})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String root;

  @override
  Future<String> read(String path) => _bundle.loadString('$root$path');
}
