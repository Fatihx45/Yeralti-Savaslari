/// Logical pixels after safe insets and any loaded banner have been removed.
class MainMenuMetrics {
  final double height;
  const MainMenuMetrics(this.height);

  bool get tight => height < 300;
  bool get compact => height < 360;
  bool get wide => height >= 450;
  double get header => wide ? 54 : 48;
  double get gutter => compact ? 10 : 14;
  double get gap => tight
      ? 4
      : compact
      ? 6
      : 8;
  double get card => compact
      ? 48
      : wide
      ? 60
      : 52;
  double get play => tight
      ? 52
      : compact
      ? 58
      : wide
      ? 70
      : 62;
  double get icon => compact
      ? 30
      : wide
      ? 36
      : 32;
  double get title => compact
      ? 14
      : wide
      ? 16
      : 15;
}
