import 'dart:convert';

import 'package:cross_file/cross_file.dart';

Future<String> downloadCsv(String csv, String filename) async {
  final file = XFile.fromData(
    utf8.encode('\uFEFF$csv'),
    mimeType: 'text/csv;charset=utf-8',
    name: filename,
  );
  await file.saveTo(filename);
  return 'Download started: $filename';
}
