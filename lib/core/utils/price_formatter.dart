import 'package:intl/intl.dart';

/// Tiện ích định dạng giá tiền (USD / VND ước tính) và phần trăm giảm giá.
class PriceFormatter {
  PriceFormatter._();

  /// Tỷ giá quy đổi cố định dùng để ước tính giá VND hiển thị cho người dùng.
  static const double usdToVndRate = 25000.0;

  static final NumberFormat _vndFormat = NumberFormat('#,##0', 'vi_VN');

  /// Định dạng giá USD chuẩn, ví dụ: `$14.99` (hoặc `Miễn phí` nếu bằng 0).
  static String formatUsd(double price) {
    if (price <= 0) return 'Miễn phí';
    return '\$${price.toStringAsFixed(2)}';
  }

  /// Quy đổi và định dạng giá VND ước tính, ví dụ: `~375.000 ₫`.
  static String formatVnd(double usdPrice) {
    if (usdPrice <= 0) return 'Miễn phí';
    final vnd = (usdPrice * usdToVndRate).round();
    return '~${_vndFormat.format(vnd)} ₫';
  }

  /// Định dạng giá theo chế độ tiền tệ người dùng chọn (`USD` hoặc `VND`).
  static String format(double usdPrice, {String currencyMode = 'USD'}) {
    if (currencyMode.toUpperCase() == 'VND') {
      return formatVnd(usdPrice);
    }
    return formatUsd(usdPrice);
  }

  /// Định dạng phần trăm giảm giá dạng `-75%`.
  static String formatDiscount(double savingsPercent) {
    final rounded = savingsPercent.round();
    if (rounded <= 0) return '0%';
    return '-$rounded%';
  }
}
