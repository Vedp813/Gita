import 'dart:convert';

import 'package:flutter/services.dart';

Future<dynamic> loadDecodedAssetJson(String baseAssetPathWithoutExt) async {
  final raw = await rootBundle.loadString('$baseAssetPathWithoutExt.json');
  return jsonDecode(raw);
}
