import 'package:flutter/services.dart';

// Numeric keyboards can return the local digits even for an integer field.
String asciiDigits(String input) => String.fromCharCodes(
  input.runes.map((c) {
    for (final zero in [0x660, 0x6f0, 0x966, 0x9e6, 0xe50, 0xff10]) {
      if (c >= zero && c < zero + 10) return c - zero + 48;
    }
    return c;
  }),
);

class JournalIntegerFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = asciiDigits(newValue.text);
    return RegExp(r'^\d{0,7}$').hasMatch(text) ? newValue : oldValue;
  }
}
