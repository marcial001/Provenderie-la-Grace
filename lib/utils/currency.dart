/// XAF / FCFA currency and unit formatting helpers.
///
/// Amounts are whole francs grouped with a thin space, which is the customary
/// way franc amounts are written in Cameroon (e.g. "1 250 000").
const String kCurrencyCode = 'XAF';

/// Formats a whole-franc amount, e.g. `1250000` -> `"1 250 000 XAF"`.
String formatXaf(int amount) {
  final String grouped = _groupThousands(amount.abs().toString());
  final String sign = amount < 0 ? '-' : '';
  return '$sign$grouped $kCurrencyCode';
}

/// Short form for chart axes and tight spaces, e.g. `1250000` -> `"1.25 M"`.
String formatXafShort(int amount) {
  final double value = amount.abs().toDouble();
  final String sign = amount < 0 ? '-' : '';
  if (value >= 1000000) {
    return '$sign${_trim(value / 1000000)} M';
  }
  if (value >= 1000) {
    return '$sign${_trim(value / 1000)} k';
  }
  return '$sign${value.toInt()}';
}

/// Formats a stock quantity in kilograms, e.g. `450` -> `"450 KG"`.
String formatKg(double kg) {
  if (kg == kg.roundToDouble()) {
    return '${_groupThousands(kg.toInt().abs().toString())} KG';
  }
  return '${kg.toStringAsFixed(1)} KG';
}

String _trim(double value) {
  final String text = value.toStringAsFixed(
    value >= 100 ? 0 : (value >= 10 ? 1 : 2),
  );
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

String _groupThousands(String digits) {
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
