DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

String toIsoDate(DateTime value) {
  final date = dateOnly(value);
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime parseIsoDate(String value) {
  return dateOnly(DateTime.parse(value));
}

String displayDate(String? value) {
  if (value == null || value.isEmpty) return '—';
  final date = parseIsoDate(value);
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String moneyFromCents(int cents, {String symbol = r'$'}) {
  return '$symbol${(cents / 100).toStringAsFixed(2)}';
}
