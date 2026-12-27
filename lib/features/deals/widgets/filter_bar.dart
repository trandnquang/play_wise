import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../models/store_info.dart';

/// Thanh tìm kiếm, lịch sử tìm kiếm gần đây và bộ lọc ưu đãi trên Tab Khám phá.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.searchController,
    required this.stores,
    required this.recentSearches,
    required this.selectedStoreId,
    required this.upperPrice,
    required this.sortBy,
    required this.hasActiveFilters,
    required this.onSearch,
    required this.onSelectRecent,
    required this.onClearRecent,
    required this.onStoreChanged,
    required this.onPriceChanged,
    required this.onSortChanged,
    required this.onResetFilters,
  });

  final TextEditingController searchController;
  final List<StoreInfo> stores;
  final List<String> recentSearches;
  final String? selectedStoreId;
  final double? upperPrice;
  final String sortBy;
  final bool hasActiveFilters;

  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSelectRecent;
  final VoidCallback onClearRecent;
  final ValueChanged<String?> onStoreChanged;
  final ValueChanged<double?> onPriceChanged;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onResetFilters;

  static const List<double?> _priceOptions = <double?>[null, 5, 10, 20, 30];

  static const Map<String, String> _sortLabels = <String, String>{
    'DealRating': 'Đề xuất tốt nhất',
    'Savings': 'Giảm sâu nhất',
    'Price': 'Giá thấp nhất',
    'Metacritic': 'Điểm chuyên gia cao',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.paddingM,
        AppSizes.paddingM,
        AppSizes.paddingM,
        AppSizes.paddingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchRow(),
          if (recentSearches.isNotEmpty) ...[
            const SizedBox(height: AppSizes.paddingS),
            _buildRecentSearchesRow(),
          ],
          const SizedBox(height: AppSizes.paddingS),
          _buildFiltersWrap(),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: onSearch,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm tên game PC (ví dụ: Witcher, Elden Ring)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Xóa từ khóa',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        searchController.clear();
                        onSearch('');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.paddingS),
        FilledButton(
          onPressed: () => onSearch(searchController.text),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          child: const Text('Tìm'),
        ),
      ],
    );
  }

  Widget _buildRecentSearchesRow() {
    return Wrap(
      spacing: AppSizes.paddingS,
      runSpacing: AppSizes.paddingXS,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Tìm gần đây:',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        for (final term in recentSearches)
          ActionChip(
            label: Text(term, style: const TextStyle(fontSize: 12)),
            visualDensity: VisualDensity.compact,
            onPressed: () => onSelectRecent(term),
          ),
        TextButton(
          onPressed: onClearRecent,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: const Text('Xóa lịch sử', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildFiltersWrap() {
    return Wrap(
      spacing: AppSizes.paddingS,
      runSpacing: AppSizes.paddingS,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _FilterDropdown<String?>(
          icon: Icons.storefront_outlined,
          value: selectedStoreId,
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Tất cả cửa hàng'),
            ),
            for (final store in stores)
              DropdownMenuItem<String?>(
                value: store.storeId,
                child: Text(store.storeName, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onStoreChanged,
        ),
        _FilterDropdown<double?>(
          icon: Icons.attach_money_rounded,
          value: upperPrice,
          items: [
            for (final price in _priceOptions)
              DropdownMenuItem<double?>(
                value: price,
                child: Text(
                  price == null ? 'Mọi mức giá' : 'Dưới \$${price.round()}',
                ),
              ),
          ],
          onChanged: onPriceChanged,
        ),
        _FilterDropdown<String>(
          icon: Icons.sort_rounded,
          value: sortBy,
          items: [
            for (final entry in _sortLabels.entries)
              DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              ),
          ],
          onChanged: (value) {
            if (value != null) onSortChanged(value);
          },
        ),
        if (hasActiveFilters)
          TextButton.icon(
            onPressed: onResetFilters,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Đặt lại bộ lọc'),
          ),
      ],
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isDense: true,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
