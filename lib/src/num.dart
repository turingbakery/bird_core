int int_dst(
  int a,
  int b,
) {
  return b - a;
}

extension SideDoubleClamp on double {
  double lowerClamp(double maxLow) => this.clamp(maxLow, double.infinity);

  double upperClamp(double maxHigh) => this.clamp(double.negativeInfinity, maxHigh);
}
