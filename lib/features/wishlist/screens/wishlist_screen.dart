import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/cheapshark_service.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../auth/screens/login_screen.dart';
import '../../deals/providers/deal_notifier.dart';
import '../../deals/screens/game_detail_screen.dart';
import '../models/wishlist_item.dart';
import '../providers/wishlist_notifier.dart';
import '../widgets/target_price_dialog.dart';
import '../widgets/wishlist_card.dart';

/// Tab 2 — Theo dõi mức giá mục tiêu (đồng bộ Supabase + đối chiếu giá lô CheapShark).
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  String? _loadedUserId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = context.read<AuthNotifier>().profile?.id;
    if (userId != null && userId != _loadedUserId) {
      _loadedUserId = userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<WishlistNotifier>().loadWishlist();
      });
    } else if (userId == null) {
      _loadedUserId = null;
    }
  }

  Future<void> _onEditItem(WishlistItem item) async {
    final result = await showTargetPriceDialog(
      context,
      gameTitle: item.title,
      currentPrice: item.currentPrice ?? item.savedPrice,
      initialTargetPrice: item.targetPrice,
      initialNote: item.note,
      isEditing: true,
    );
    if (!mounted || result == null) return;

    final notifier = context.read<WishlistNotifier>();
    final success = await notifier.updateTargetPrice(
      item.id,
      targetPrice: result.targetPrice,
      note: result.note,
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã cập nhật mức giá mục tiêu.'
              : (notifier.error ?? 'Không thể cập nhật mục theo dõi.'),
        ),
      ),
    );
  }

  Future<void> _onDeleteItem(WishlistItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa game khỏi danh sách?'),
        content: Text('Bạn có chắc muốn bỏ theo dõi "${item.title}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    final notifier = context.read<WishlistNotifier>();
    final success = await notifier.deleteItem(item.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã xóa "${item.title}" khỏi danh sách theo dõi.'
              : (notifier.error ?? 'Không thể xóa mục theo dõi.'),
        ),
      ),
    );
  }

  Future<void> _openStoreDeal(String dealId) async {
    final uri = Uri.parse(CheapSharkService.redirectUrl(dealId));
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!mounted || launched) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Không thể mở liên kết cửa hàng.')),
    );
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final wishlist = context.watch<WishlistNotifier>();
    final dealNotifier = context.watch<DealNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.tabWishlist),
        actions: [
          if (auth.isAuthenticated)
            IconButton(
              tooltip: 'Đối chiếu giá mới nhất',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: wishlist.isLoading
                  ? null
                  : () => context.read<WishlistNotifier>().loadWishlist(),
            ),
          const SizedBox(width: AppSizes.paddingS),
        ],
      ),
      body: auth.isAuthenticated
          ? _buildAuthenticatedBody(wishlist, dealNotifier, auth.currencyMode)
          : EmptyStateView(
              icon: Icons.lock_outline_rounded,
              title: 'Đăng nhập để theo dõi mức giá mục tiêu',
              subtitle:
                  'Lưu game yêu thích lên Supabase và tự động đối chiếu giá thấp nhất theo thời gian thực.',
              actionLabel: 'Đăng nhập ngay',
              onAction: _openLogin,
            ),
    );
  }

  /// Thực thi đúng 4 trạng thái bắt buộc: Loading -> Error -> Empty -> Data.
  Widget _buildAuthenticatedBody(
    WishlistNotifier wishlist,
    DealNotifier dealNotifier,
    String currencyMode,
  ) {
    if (wishlist.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final errorMessage = wishlist.error;
    if (errorMessage != null && wishlist.items.isEmpty) {
      return ErrorRetryView(
        message: errorMessage,
        onRetry: () => context.read<WishlistNotifier>().loadWishlist(),
      );
    }

    if (wishlist.items.isEmpty) {
      return const EmptyStateView(
        icon: Icons.favorite_border_rounded,
        title: 'Chưa có game nào đang theo dõi',
        subtitle:
            'Hãy mở một game bất kỳ ở tab Khám phá và nhấn "Theo dõi giá" để đặt mức giá mong muốn.',
      );
    }

    final warning = wishlist.priceSyncWarning;

    return RefreshIndicator(
      onRefresh: () => context.read<WishlistNotifier>().loadWishlist(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              if (warning != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingM,
                    AppSizes.paddingM,
                    AppSizes.paddingM,
                    0,
                  ),
                  child: MaterialBanner(
                    backgroundColor: AppColors.saleBackground,
                    leading: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.saleAccent,
                    ),
                    content: Text(
                      warning,
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            context.read<WishlistNotifier>().loadWishlist(),
                        child: const Text(AppStrings.retry),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  itemCount: wishlist.items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.paddingM),
                  itemBuilder: (context, index) {
                    final item = wishlist.items[index];
                    final dealId = item.cheapestDealId;
                    final storeId = item.cheapestStoreId;
                    return WishlistCard(
                      item: item,
                      currencyMode: currencyMode,
                      storeName: storeId != null
                          ? dealNotifier.storeNameOf(storeId)
                          : null,
                      onTapDetail: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GameDetailScreen(
                              gameId: item.gameId,
                              initialTitle: item.title,
                              initialThumb: item.thumbUrl,
                              heroTag: 'wishlist-thumb-${item.gameId}',
                            ),
                          ),
                        );
                      },
                      onEdit: () => _onEditItem(item),
                      onDelete: () => _onDeleteItem(item),
                      onOpenStore: dealId != null
                          ? () => _openStoreDeal(dealId)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
