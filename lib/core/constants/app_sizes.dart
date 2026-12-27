/// Kích thước chuẩn cho khoảng cách, bo góc và độ rộng tối đa trên Web/Chrome.
class AppSizes {
  AppSizes._();

  // Khoảng cách (Padding / Gap)
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;

  // Bo góc (Border Radius)
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;

  // Giới hạn độ rộng nội dung cho giao diện Responsive trên Chrome
  static const double maxContentWidth = 1200.0;
  static const double maxFormWidth = 480.0;
}
