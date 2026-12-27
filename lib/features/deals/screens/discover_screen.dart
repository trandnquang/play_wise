import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../auth/providers/auth_notifier.dart';
import '../models/game_deal.dart';
import '../providers/deal_notifier.dart';
import '../widgets/deal_card.dart';
import '../widgets/filter_bar.dart';
import 'game_detail_screen.dart';

/// Tab 1 — Khám phá ưu đãi game PC từ CheapShark (lưới responsive 4 trạng thái).
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key, this.onDealTap});

  final ValueChanged<GameDeal>? onDealTap;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DealNotifier>().initialize();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onDealTap(GameDeal deal) {
    final handler = widget.onDealTap;
    if (handler != null) {
      handler(deal);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameDetailScreen(
          gameId: deal.gameId,
          initialTitle: deal.title,
          initialThumb: deal.thumb,
          initialSteamAppId: deal.steamAppId,
          heroTag: 'game-thumb-${deal.dealId}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dealNotifier = context.watch<DealNotifier>();
    final authNotifier = context.watch<AuthNotifier>();
    final currencyMode = authNotifier.currencyMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('${AppStrings.appName} — ${AppStrings.tabDiscover}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: OutlinedButton(
              onPressed: () => authNotifier.setCurrencyMode(
                currencyMode == 'USD' ? 'VND' : 'USD',
              ),
              child: Text(currencyMode),
            ),
          ),
          IconButton(
            tooltip: 'Tải lại ưu đãi',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: dealNotifier.isLoading
                ? null
                : () => context.read<DealNotifier>().refreshDeals(),
          ),
          const SizedBox(width: AppSizes.paddingS),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            children: [
              FilterBar(
                searchController: _searchController,
                stores: dealNotifier.activeStores,
                recentSearches: dealNotifier.recentSearches,
                selectedStoreId: dealNotifier.selectedStoreId,
                upperPrice: dealNotifier.upperPrice,
                sortBy: dealNotifier.sortBy,
                hasActiveFilters: dealNotifier.hasActiveFilters,
                onSearch: (q) => context.read<DealNotifier>().search(q),
                onSelectRecent: (term) {
                  _searchController.text = term;
                  context.read<DealNotifier>().search(term);
                },
                onClearRecent: () =>
                    context.read<DealNotifier>().clearRecentSearches(),
                onStoreChanged: (id) =>
                    context.read<DealNotifier>().setStoreFilter(id),
                onPriceChanged: (price) =>
                    context.read<DealNotifier>().setUpperPrice(price),
                onSortChanged: (sort) =>
                    context.read<DealNotifier>().setSortBy(sort),
                onResetFilters: () {
                  _searchController.clear();
                  context.read<DealNotifier>().resetFilters();
                },
              ),
              Expanded(child: _buildBody(dealNotifier, currencyMode)),
            ],
          ),
        ),
      ),
    );
  }

  /// Thực thi đúng thứ tự 4 trạng thái bắt buộc: Loading -> Error -> Empty -> Data.
  Widget _buildBody(DealNotifier dealNotifier, String currencyMode) {
    if (dealNotifier.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final errorMessage = dealNotifier.error;
    if (errorMessage != null) {
      return ErrorRetryView(
        message: errorMessage,
        onRetry: () => context.read<DealNotifier>().refreshDeals(),
      );
    }

    if (dealNotifier.deals.isEmpty) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Không tìm thấy ưu đãi phù hợp',
        subtitle: 'Hãy thử đổi từ khóa tìm kiếm hoặc nới lỏng bộ lọc hiện tại.',
        actionLabel: dealNotifier.hasActiveFilters ? 'Đặt lại bộ lọc' : null,
        onAction: dealNotifier.hasActiveFilters
            ? () {
                _searchController.clear();
                context.read<DealNotifier>().resetFilters();
              }
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<DealNotifier>().refreshDeals(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _columnsForWidth(constraints.maxWidth);
          return GridView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: AppSizes.paddingM,
              mainAxisSpacing: AppSizes.paddingM,
              mainAxisExtent: 310,
            ),
            itemCount: dealNotifier.deals.length,
            itemBuilder: (context, index) {
              final deal = dealNotifier.deals[index];
              return DealCard(
                deal: deal,
                storeName: dealNotifier.storeNameOf(deal.storeId),
                currencyMode: currencyMode,
                onTap: () => _onDealTap(deal),
              );
            },
          );
        },
      ),
    );
  }

  int _columnsForWidth(double width) {
    if (width < 460) return 1;
    if (width < 650) return 2;
    if (width <= 1050) return 3;
    return 4;
  }
}
