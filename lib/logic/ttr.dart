/// One INR reading for the time-in-range calculation.
typedef InrPoint = ({DateTime at, double value});

/// Time in therapeutic range (TTR) using the Rosendaal method: INR is assumed
/// to change linearly between consecutive readings, and the share of time
/// spent inside [min, max] is measured. Returns a fraction 0–1, or null when
/// there are fewer than 2 readings or no time passes between them.
///
/// This is an estimate and must be labelled as one in the UI (PRD FR-7).
double? rosendaalTtr(List<InrPoint> readings, double min, double max) {
  if (readings.length < 2) return null;
  final sorted = [...readings]..sort((a, b) => a.at.compareTo(b.at));

  var total = 0.0;
  var inRange = 0.0;
  for (var i = 0; i < sorted.length - 1; i++) {
    final a = sorted[i], b = sorted[i + 1];
    final span = b.at.difference(a.at).inMinutes.toDouble();
    if (span <= 0) continue;
    total += span;
    inRange += span * _fractionInRange(a.value, b.value, min, max);
  }
  if (total == 0) return null;
  return inRange / total;
}

/// Share of a straight line from [v1] to [v2] that lies within [min, max].
double _fractionInRange(double v1, double v2, double min, double max) {
  if (v1 == v2) return (v1 >= min && v1 <= max) ? 1 : 0;
  final lo = v1 < v2 ? v1 : v2;
  final hi = v1 < v2 ? v2 : v1;
  final overlap = (hi < max ? hi : max) - (lo > min ? lo : min);
  return overlap <= 0 ? 0 : overlap / (hi - lo);
}
