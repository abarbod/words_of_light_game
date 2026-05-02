const String _western = '0123456789';
const String _arabic = '٠١٢٣٤٥٦٧٨٩';

/// Convert any number-bearing string to Arabic-Indic digits.
/// Tajawal does NOT auto-convert — always pass scores/counts through here
/// before display when the active locale is Arabic.
String toArabicNumerals(int value) {
  final str = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    final ch = str[i];
    final idx = _western.indexOf(ch);
    buf.write(idx >= 0 ? _arabic[idx] : ch);
  }
  return buf.toString();
}

/// Format a number for the active locale: Arabic-Indic for `ar`, Western
/// digits everywhere else.
String localizedNumber(int value, {required String localeCode}) {
  return localeCode.startsWith('ar') ? toArabicNumerals(value) : '$value';
}
