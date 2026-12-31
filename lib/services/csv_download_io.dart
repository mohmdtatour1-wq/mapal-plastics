import 'dart:io';

Future<String> downloadCsv(String csv, String filename) async {
  final home =
      Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  if (home == null) throw UnsupportedError('Downloads folder is unavailable');
  final dir = Directory('$home${Platform.pathSeparator}Downloads');
  if (!await dir.exists()) {
    throw UnsupportedError('Downloads folder is unavailable');
  }
  final file = File('${dir.path}${Platform.pathSeparator}$filename');
  await file.writeAsString('\uFEFF$csv', flush: true);
  return file.path;
}
