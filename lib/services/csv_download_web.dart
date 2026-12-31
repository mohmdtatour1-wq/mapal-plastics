import 'dart:convert';
import 'dart:html' as html;

Future<String> downloadCsv(String csv, String filename) async {
  final bytes = utf8.encode('\uFEFF$csv');
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)..download = filename;
  html.document.body!.append(anchor);
  anchor.click();
  anchor.remove();
  await Future<void>.delayed(const Duration(seconds: 1));
  html.Url.revokeObjectUrl(url);
  return 'Download started: $filename';
}
