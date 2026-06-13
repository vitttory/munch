import 'dart:math' as math;

/// Nice Y-axis bounds for fl_chart so labels do not overlap or clip.
class AnalyticsChartScale {
  const AnalyticsChartScale({required this.maxY, required this.interval});

  final double maxY;
  final double interval;

  static AnalyticsChartScale forValues(Iterable<double> values) {
    final maxVal = values.fold(0.0, math.max);
    if (maxVal <= 0) {
      return const AnalyticsChartScale(maxY: 1, interval: 0.25);
    }
    final maxY = _niceCeil(maxVal * 1.12);
    final interval = _niceInterval(maxY);
    return AnalyticsChartScale(maxY: maxY, interval: interval);
  }

  static double _niceCeil(double value) {
    if (value <= 0) return 1;
    final exp = math.pow(10, (math.log(value) / math.ln10).floor()).toDouble();
    final fraction = value / exp;
    double nice;
    if (fraction <= 1) {
      nice = 1;
    } else if (fraction <= 2) {
      nice = 2;
    } else if (fraction <= 5) {
      nice = 5;
    } else {
      nice = 10;
    }
    return nice * exp;
  }

  static double _niceInterval(double maxY) {
    if (maxY <= 1) return 0.25;
    if (maxY <= 5) return 1;
    if (maxY <= 10) return 2;
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 500) return 100;
    if (maxY <= 1000) return 200;
    if (maxY <= 5000) return 1000;
    if (maxY <= 10000) return 2000;
    return _niceCeil(maxY / 4);
  }

  bool shouldShowLabel(double value) {
    if (value < 0 || value > maxY + 0.001) return false;
    if (value == 0) return true;
    final steps = (value / interval).round();
    return (steps * interval - value).abs() <= interval * 0.05;
  }
}
