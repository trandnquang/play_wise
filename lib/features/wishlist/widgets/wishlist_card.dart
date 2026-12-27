import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../core/widgets/game_thumbnail.dart';
import '../models/wishlist_item.dart';

/// Thẻ hiển thị một game trong Tab Theo dõi kèm trạng thái chạm giá mục tiêu.
class WishlistCard extends StatelessWidget {
  const WishlistCard({
    super.key,
    required this.item,
    required this.currencyMode,
    required this.storeName,
    required this.onTapDetail,
    required this.onEdit,
    required this.onDelete,
    this.onOpenStore,
  });

  final WishlistItem item;
  final String currencyMode;
  final String? storeName;
  final VoidCallback onTapDetail;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onOpenStore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final reached = item.isTargetReached;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        side: BorderSide(
          color: reached
              ? AppColors.success
              : colorScheme.outlineVariant,
          width: reached ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTapDetail,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 540;
              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GameThumbnail(imageUrl: item.thumbUrl),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildDetails(context),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 200,
                    child: GameThumbnail(imageUrl: item.thumbUrl),
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  Expanded(child: _buildDetails(context)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final livePrice = item.currentPrice;
    final delta = item.priceSavedSinceAdded;
    final noteText = item.note;
    final store = storeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Sửa mức giá mục tiêu',
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Xóa khỏi danh sách',
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.error,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
        if (item.isTargetReached) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.notifications_active_rounded,
                    size: 14, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  AppStrings.targetReachedBadge,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSizes.paddingS),
        Wrap(
          spacing: AppSizes.paddingM,
          runSpacing: AppSizes.paddingS,
          children: [
            _PriceMetric(
              label: 'Giá hiện tại${store != null ? ' ($store)' : ''}',
              value: livePrice != null
                  ? PriceFormatter.format(livePrice, currencyMode: currencyMode)
                  : 'Chưa cập nhật',
              valueColor: item.isTargetReached
                  ? AppColors.success
                  : AppColors.saleAccent,
            ),
            _PriceMetric(
              label: AppStrings.targetPrice,
              value: PriceFormatter.format(
                item.targetPrice,
                currencyMode: currencyMode,
              ),
              valueColor: AppColors.primary,
            ),
            _PriceMetric(
              label: 'Giá lúc lưu',
              value: PriceFormatter.format(
                item.savedPrice,
                currencyMode: currencyMode,
              ),
            ),
          ],
        ),
        if (delta != null && delta.abs() >= 0.01) ...[
          const SizedBox(height: AppSizes.paddingS),
          Text(
            delta > 0
                ? 'Đã giảm thêm ${PriceFormatter.format(delta, currencyMode: currencyMode)} so với lúc lưu'
                : 'Đã tăng ${PriceFormatter.format(delta.abs(), currencyMode: currencyMode)} so với lúc lưu',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: delta > 0 ? AppColors.success : AppColors.textSecondary,
            ),
          ),
        ],
        if (noteText != null && noteText.isNotEmpty) ...[
          const SizedBox(height: AppSizes.paddingS),
          Text(
            'Ghi chú: $noteText',
            style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
        if (onOpenStore != null) ...[
          const SizedBox(height: AppSizes.paddingM),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: onOpenStore,
              style: FilledButton.styleFrom(
                backgroundColor:
                    item.isTargetReached ? AppColors.success : AppColors.primary,
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text(AppStrings.goToStore),
            ),
          ),
        ],
      ],
    );
  }
}

class _PriceMetric extends StatelessWidget {
  const _PriceMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: valueColor,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
