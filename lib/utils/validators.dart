String? validateDouble(String value, {double? min, double? max}) {
  final v = double.tryParse(value);
  if (v == null) return "Value must be a number!";

  if (min != null && v < min) return "Value must be greater or equal $min!";
  if (max != null && v > max) return "Value must be smaller or equal $max!";
  return null;
}
String? validateInt(String value, {int? min, int? max}) {
  final v = int.tryParse(value);
  if (v == null) return "Value must be an integer!";

  if (min != null && v < min) return "Value must be greater or equal $min!";
  if (max != null && v > max) return "Value must be smaller or equal $max!";
  return null;
}
