import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';

final bool _isFlutterTest = Platform.environment.containsKey('FLUTTER_TEST');

dynamic _decompressAndDecodeGzip(Uint8List compressedBytes) {
  final utf8Bytes = gzip.decode(compressedBytes);
  return jsonDecode(utf8.decode(utf8Bytes));
}

Future<dynamic> loadDecodedAssetJson(String baseAssetPathWithoutExt) async {
  try {
    final byteData = await rootBundle.load('$baseAssetPathWithoutExt.json.gz');
    final compressed = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
    // Offload larger payloads (> 48 KB compressed) to a worker Isolate on real devices
    // so main-isolate 120Hz rendering never drops a single microsecond.
    if (!_isFlutterTest && compressed.lengthInBytes > 49152) {
      final transferable = Uint8List.fromList(compressed);
      return await Isolate.run(() => _decompressAndDecodeGzip(transferable));
    }
    return _decompressAndDecodeGzip(compressed);
  } catch (_) {
    final raw = await rootBundle.loadString('$baseAssetPathWithoutExt.json');
    if (!_isFlutterTest && raw.length > 100000) {
      return await Isolate.run(() => jsonDecode(raw));
    }
    return jsonDecode(raw);
  }
}
