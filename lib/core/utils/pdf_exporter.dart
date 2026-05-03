import 'pdf_exporter_stub.dart' if (dart.library.io) 'pdf_exporter_io.dart';

Future<String> saveAndOpenPdf({
  required List<int> bytes,
  required String fileName,
}) {
  return saveAndOpenPdfImpl(bytes: bytes, fileName: fileName);
}
