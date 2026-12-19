/// Smallest and largest dose accepted, in mg.
const minDoseMg = 0.25;
const maxDoseMg = 20.0;

/// Parses a typed dose. Returns null unless it is between [minDoseMg] and
/// [maxDoseMg] in steps of 0.25 mg (half and quarter tablets).
double? parseDose(String s) {
  final v = double.tryParse(s.trim().replaceAll(',', '.'));
  if (v == null || v < minDoseMg || v > maxDoseMg) return null;
  final quarters = v * 4;
  if ((quarters - quarters.round()).abs() > 1e-9) return null;
  return quarters.round() / 4;
}
