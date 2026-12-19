String? validateInt(String value) {
  final v = int.tryParse(value);
  if (v == null) {
    return "Value must be an integer!";
  }
  if (v < 1) {
    return "Value must be bigger than 0!";
  }

  return null;
}
String? validateDouble(String value) {
  final v = double.tryParse(value);
  if (v == null) {
    return "Value must be a number!";
  }
  if (!(v > 0)) {
    return "Value must be bigger than 0!";
  }

  return null;
}
