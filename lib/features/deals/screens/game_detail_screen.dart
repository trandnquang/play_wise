import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/cheapshark_service.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/game_thumbnail.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../auth/screens/login_screen.dart';
import '../../wishlist/providers/wishlist_notifier.dart';
import '../../wishlist/widgets/target_price_dialog.dart';
import '../models/game_detail.dart';
import '../providers/deal_notifier.dart';
import '../widgets/store_deal_row.dart';

/// Màn hình Chi tiết game (dùng `StatefulWidget` + `setState`, Hero, giá thấp nhất lịch sử & bảng so sánh cửa hàng).
class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({
    super.key,
    required this.gameId,
    this.initialTitle = '',
    this.initialThumb = '',
    this.initialSteamAppId,
    this.heroTag,
  });

  final String gameId;
  final String initialTitle;
  final String initialThumb;
  final String? initialSteamAppId;
  final String? heroTag;

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  GameDetail? _detail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchDetail();
    });
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final service = context.read<CheapSharkService>();
    try {
      final result = await service.getGameDetail(widget.gameId);
      if (!mounted) return;
      setState(() {
        _detail = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = service.errorMessage(e);
        _isLoading = false;
      });
    }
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
      const SnackBar(
        content: Text('Không thể mở đường dẫn cửa hàng trên trình duyệt.'),
      ),
    );
  }

  Future<void> _onTrackGame(GameDetail detail) async {
    final auth = context.read<AuthNotifier>();
    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Vui lòng đăng nhập để lưu game vào danh sách theo dõi.',
          ),
          action: SnackBarAction(
            label: 'Đăng nhập',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ),
      );
      return;
    }

    final wishlist = context.read<WishlistNotifier>();
    final existing = wishlist.findByGameId(detail.gameId);
    final currentPrice = detail.lowestCurrentPrice ?? detail.cheapestPriceEver;

    final result = await showTargetPriceDialog(
      context,
      gameTitle: detail.title,
      currentPrice: currentPrice,
      initialTargetPrice: existing?.targetPrice,
      initialNote: existing?.note,
      isEditing: existing != null,
    );
    if (!mounted || result == null) return;

    final bestDeal = detail.deals.isNotEmpty ? detail.deals.first : null;
    final bestThumbUrl = GameThumbnail.preferredUrl(
      imageUrl: detail.thumb.isNotEmpty ? detail.thumb : widget.initialThumb,
      steamAppId: detail.steamAppId ?? widget.initialSteamAppId,
    );
    final success = await wishlist.saveWishlistItem(
      gameId: detail.gameId,
      title: detail.title,
      thumbUrl: bestThumbUrl,
      savedPrice: currentPrice,
      targetPrice: result.targetPrice,
      note: result.note,
      currentDealId: bestDeal?.dealId,
      currentStoreId: bestDeal?.storeId,
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã lưu "${detail.title}" vào danh sách theo dõi!'
              : (wishlist.error ?? 'Không thể lưu vào danh sách theo dõi.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final dealNotifier = context.watch<DealNotifier>();
    final currencyMode = auth.currencyMode;
    final title = _detail?.title.isNotEmpty == true
        ? _detail?.title ?? widget.initialTitle
        : (widget.initialTitle.isNotEmpty
              ? widget.initialTitle
              : 'Chi tiết game');

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: OutlinedButton(
              onPressed: () =>
                  auth.setCurrencyMode(currencyMode == 'USD' ? 'VND' : 'USD'),
              child: Text(currencyMode),
            ),
          ),
          const SizedBox(width: AppSizes.paddingS),
        ],
      ),
      body: _buildBody(dealNotifier, currencyMode),
    );
  }

  /// Đúng thứ tự 4 trạng thái: Loading -> Error -> Empty -> Data.
  Widget _buildBody(DealNotifier dealNotifier, String currencyMode) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final errorMessage = _error;
    if (errorMessage != null) {
      return ErrorRetryView(message: errorMessage, onRetry: _fetchDetail);
    }

    final detail = _detail;
    if (detail == null) {
      return const EmptyStateView(
        icon: Icons.videogame_asset_off_outlined,
        title: 'Không tìm thấy thông tin chi tiết game.',
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 800;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildOverviewPanel(detail, currencyMode),
                      ),
                      const SizedBox(width: AppSizes.paddingL),
                      Expanded(
                        flex: 6,
                        child: _buildStoreComparison(
                          detail,
                          dealNotifier,
                          currencyMode,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildOverviewPanel(detail, currencyMode),
                    const SizedBox(height: AppSizes.paddingL),
                    _buildStoreComparison(detail, dealNotifier, currencyMode),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewPanel(GameDetail detail, String currencyMode) {
    final thumbUrl = detail.thumb.isNotEmpty
        ? detail.thumb
        : widget.initialThumb;
    final tag = widget.heroTag ?? 'game-thumb-${widget.gameId}';
    final date = detail.cheapestPriceDate;
    final formattedDate =
        date != null ? DateFormat('dd/MM/yyyy').format(date) : null;
    final wishlist = context.watch<WishlistNotifier>();
    final trackedItem = wishlist.findByGameId(detail.gameId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Hero(
          tag: tag,
          child: GameThumbnail(
            imageUrl: thumbUrl,
            steamAppId: detail.steamAppId ?? widget.initialSteamAppId,
            borderRadius: AppSizes.radiusM,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        Text(
          detail.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        AppStrings.historicalLow,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (detail.isAtHistoricalLow)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successBackground,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Đang chạm đáy!',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.paddingS),
                Text(
                  PriceFormatter.format(
                    detail.cheapestPriceEver,
                    currencyMode: currencyMode,
                  ),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
                if (formattedDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Ghi nhận vào ngày $formattedDate',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        FilledButton.icon(
          onPressed: wishlist.isSaving ? null : () => _onTrackGame(detail),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor:
                trackedItem != null ? AppColors.success : AppColors.primary,
          ),
          icon: Icon(
            trackedItem != null
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
          ),
          label: Text(
            trackedItem != null
                ? 'Đang theo dõi (Mục tiêu: ${PriceFormatter.format(trackedItem.targetPrice, currencyMode: currencyMode)})'
                : 'Theo dõi mức giá mục tiêu',
          ),
        ),
      ],
    );
  }

  Widget _buildStoreComparison(
    GameDetail detail,
    DealNotifier dealNotifier,
    String currencyMode,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'So sánh giá giữa các cửa hàng (${detail.deals.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: AppSizes.paddingS),
        if (detail.deals.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSizes.paddingL),
              child: Text(
                'Hiện chưa có ưu đãi khả dụng tại các cửa hàng.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          for (var i = 0; i < detail.deals.length; i++) ...[
            StoreDealRow(
              option: detail.deals[i],
              storeName: dealNotifier.storeNameOf(detail.deals[i].storeId),
              currencyMode: currencyMode,
              isBestPrice: i == 0,
              onOpenStore: () => _openStoreDeal(detail.deals[i].dealId),
            ),
            if (i < detail.deals.length - 1)
              const SizedBox(height: AppSizes.paddingS),
          ],
      ],
    );
  }
}
