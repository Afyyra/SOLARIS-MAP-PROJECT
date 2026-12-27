/// Turns the text inside a QR code or barcode into a matric number.
///
/// Returns null when the code is not a student matric number, so the scanner
/// ignores food packets, URLs and so on. Same pattern as
/// AuthViewModel.detectRole, e.g. A24CS0160.
String? parseMatric(String? raw) {
  final value = raw?.trim().toUpperCase() ?? '';
  return RegExp(r'^A\d{2}[A-Z]{2}\d{4}$').hasMatch(value) ? value : null;
}
