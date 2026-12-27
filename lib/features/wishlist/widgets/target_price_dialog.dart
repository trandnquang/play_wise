import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/price_formatter.dart';

/// Kết quả người dùng xác nhận trong hộp thoại đặt mức giá mục tiêu.
class TargetPriceResult {
  const TargetPriceResult({
    required this.targetPrice,
    this.note,
  });

  final double targetPrice;
  final String? note;
}

/// Mở hộp thoại đặt hoặc chỉnh sửa mức giá mục tiêu (USD) và ghi chú cho game.
Future<TargetPriceResult?> showTargetPriceDialog(
  BuildContext context, {
  required String gameTitle,
  required double currentPrice,
  double? initialTargetPrice,
  String? initialNote,
  bool isEditing = false,
}) {
  return showDialog<TargetPriceResult>(
    context: context,
    builder: (_) => TargetPriceDialog(
      gameTitle: gameTitle,
      currentPrice: currentPrice,
      initialTargetPrice: initialTargetPrice,
      initialNote: initialNote,
      isEditing: isEditing,
    ),
  );
}

class TargetPriceDialog extends StatefulWidget {
  const TargetPriceDialog({
    super.key,
    required this.gameTitle,
    required this.currentPrice,
    this.initialTargetPrice,
    this.initialNote,
    this.isEditing = false,
  });

  final String gameTitle;
  final double currentPrice;
  final double? initialTargetPrice;
  final String? initialNote;
  final bool isEditing;

  @override
  State<TargetPriceDialog> createState() => _TargetPriceDialogState();
}

class _TargetPriceDialogState extends State<TargetPriceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final defaultTarget = widget.initialTargetPrice ??
        (widget.currentPrice > 0
            ? (widget.currentPrice * 0.8)
            : 9.99);
    _priceController = TextEditingController(
      text: defaultTarget.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: widget.initialNote ?? '');
  }

  @override
  void dispose() {
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _applyPercent(double ratio) {
    if (widget.currentPrice <= 0) return;
    final value = (widget.currentPrice * ratio).clamp(0.5, 9999.0);
    _priceController.text = value.toStringAsFixed(2);
  }

  void _onSubmit() {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    final parsed = double.tryParse(
      _priceController.text.trim().replaceAll(',', '.'),
    );
    if (parsed == null) return;

    Navigator.of(context).pop(
      TargetPriceResult(
        targetPrice: double.parse(parsed.toStringAsFixed(2)),
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Sửa mức giá mục tiêu' : 'Theo dõi mức giá',
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.gameTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Text(
                  'Giá thấp nhất hiện tại: '
                  '${PriceFormatter.formatUsd(widget.currentPrice)} '
                  '(${PriceFormatter.formatVnd(widget.currentPrice)})',
                  style: textTheme.bodySmall,
                ),
                if (widget.currentPrice > 0) ...[
                  const SizedBox(height: AppSizes.paddingS),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      ActionChip(
                        label: const Text('Bằng giá hiện tại'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _applyPercent(1.0),
                      ),
                      ActionChip(
                        label: const Text('Giảm thêm 20%'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _applyPercent(0.8),
                      ),
                      ActionChip(
                        label: const Text('Giảm thêm 40%'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _applyPercent(0.6),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSizes.paddingM),
                TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: '${AppStrings.targetPrice} (USD)',
                    prefixText: r'$ ',
                    hintText: 'Ví dụ: 9.99',
                  ),
                  validator: (value) {
                    final clean = (value ?? '').trim().replaceAll(',', '.');
                    final parsed = double.tryParse(clean);
                    if (parsed == null || parsed <= 0) {
                      return 'Vui lòng nhập mức giá mục tiêu lớn hơn 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.paddingM),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú (không bắt buộc)',
                    hintText: 'Ví dụ: Chờ dịp Steam Summer Sale...',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _onSubmit,
          child: Text(widget.isEditing ? 'Lưu thay đổi' : 'Lưu theo dõi'),
        ),
      ],
    );
  }
}
