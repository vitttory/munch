/// API `expiry_date` is a calendar date (`yyyy-MM-dd`), not a full timestamp.
String productExpiryDateToJson(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime productExpiryDateFromJson(Object? json) {
  final raw = json as String;
  return DateTime.parse(raw.split('T').first);
}

String? productExpiryDateToJsonNullable(DateTime? date) =>
    date == null ? null : productExpiryDateToJson(date);

DateTime? productExpiryDateFromJsonNullable(Object? json) =>
    json == null ? null : productExpiryDateFromJson(json);
