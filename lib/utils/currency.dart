/// XAF / FCFA currency and unit formatting helpers.
///
/// Amounts are whole francs grouped with a thin space, which is how franc
/// amounts are written in Cameroon (e.g. `1 250 000`). The wireframe leans on
/// `toLocaleString('fr-FR')` for exactly this, so the output matches it without
/// pulling in `intl`.
const String kCurrencyCode = 'XAF';

/// Formats a whole-franc amount, e.g. `1250000` -> `"1 250 000"`.
///
/// Returns the grouped digits only; callers append the currency code so they
/// can style the unit differently, as the wireframe does.
String formatAmount(int amount) {
  final String sign = amount < 0 ? '-' : '';
  return '$sign${_groupThousands(amount.abs().toString())}';
}

/// Formats a whole-franc amount with its unit, e.g. `"1 250 000 XAF"`.
String formatXaf(int amount) => '${formatAmount(amount)} $kCurrencyCode';

/// Compact axis label in thousands, matching the wireframe's `value / 1000 + 'k'`.
///
/// `45000` -> `"45k"`, `3150000` -> `"3150k"`.
String formatAxisTick(int amount) => '${(amount / 1000).round()}k';

/// Formats a stock quantity in kilograms, e.g. `450` -> `"450"`, `12.5` -> `"12.5"`.
///
/// The unit is written separately so screens can emphasise it, as the design
/// does on the metric cards.
String formatQuantityValue(double kg) {
  if (kg == kg.roundToDouble()) {
    return _groupThousands(kg.toInt().abs().toString());
  }
  return kg.toStringAsFixed(1);
}

/// Formats a stock quantity with its unit, e.g. `"450 KG"`.
String formatKg(double kg) => '${formatQuantityValue(kg)} KG';

/// Groups a run of digits with thin spaces every three characters.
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
