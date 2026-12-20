import 'asset_json_loader_stub.dart'
    if (dart.library.io) 'asset_json_loader_io.dart' as impl;

/// Ultra-fast lossless JSON & Gzipped-JSON (`.json.gz`) asset loader.
/// Uses native C++ zlib decompression and background worker Isolates on mobile/desktop
/// so large multilingual packs decode in milliseconds with 0.0ms UI frame jank.
class AssetJsonLoader {
  AssetJsonLoader._();

  static Future<dynamic> loadDecoded(String baseAssetPathWithoutExt) =>
      impl.loadDecodedAssetJson(baseAssetPathWithoutExt);
}
