import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

/// Ảnh bìa game tỉ lệ 16:9 đồng nhất, tự động ưu tiên ảnh Steam HD rồi fallback dần:
/// `capsule_616x353.jpg` -> `header.jpg` -> CheapShark `thumb` -> biểu tượng mặc định.
class GameThumbnail extends StatefulWidget {
  const GameThumbnail({
    super.key,
    required this.imageUrl,
    this.steamAppId,
    this.borderRadius = AppSizes.radiusS,
  });

  final String imageUrl;
  final String? steamAppId;
  final double borderRadius;

  /// Tạo danh sách URL ứng viên theo thứ tự ưu tiên từ độ phân giải cao nhất đến ảnh dự phòng.
  static List<String> resolveCandidates({
    required String imageUrl,
    String? steamAppId,
  }) {
    final urls = <String>[];
    final cleanAppId = steamAppId?.trim() ?? '';
    if (cleanAppId.isNotEmpty) {
      urls.add(
        'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/$cleanAppId/capsule_616x353.jpg',
      );
      urls.add(
        'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/$cleanAppId/header.jpg',
      );
    }
    final cleanThumb = imageUrl.trim();
    if (cleanThumb.isNotEmpty && !urls.contains(cleanThumb)) {
      urls.add(cleanThumb);
    }
    return urls;
  }

  /// Trả về URL ảnh HD tốt nhất (dùng khi lưu `thumb_url` vào Supabase Wishlist).
  static String preferredUrl({
    required String imageUrl,
    String? steamAppId,
  }) {
    final candidates = resolveCandidates(
      imageUrl: imageUrl,
      steamAppId: steamAppId,
    );
    return candidates.isNotEmpty ? candidates.first : '';
  }

  @override
  State<GameThumbnail> createState() => _GameThumbnailState();
}

class _GameThumbnailState extends State<GameThumbnail> {
  late List<String> _candidates;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _resetCandidates();
  }

  @override
  void didUpdateWidget(covariant GameThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl ||
        oldWidget.steamAppId != widget.steamAppId) {
      _resetCandidates();
    }
  }

  void _resetCandidates() {
    _candidates = GameThumbnail.resolveCandidates(
      imageUrl: widget.imageUrl,
      steamAppId: widget.steamAppId,
    );
    _currentIndex = 0;
  }

  void _tryNextCandidate(int failedIndex) {
    if (failedIndex != _currentIndex) return;
    if (_currentIndex + 1 >= _candidates.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || failedIndex != _currentIndex) return;
      setState(() => _currentIndex = failedIndex + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValidUrl = _currentIndex < _candidates.length;
    final activeIndex = _currentIndex;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: isDark
              ? AppColors.darkSurfaceVariant
              : AppColors.surfaceVariant,
          child: !hasValidUrl
              ? const _ThumbnailFallback()
              : Image.network(
                  _candidates[activeIndex],
                  key: ValueKey<String>(_candidates[activeIndex]),
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    if (activeIndex + 1 < _candidates.length) {
                      _tryNextCandidate(activeIndex);
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    return const _ThumbnailFallback();
                  },
                ),
        ),
      ),
    );
  }
}

class _ThumbnailFallback extends StatelessWidget {
  const _ThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.sports_esports_outlined,
        size: 36,
        color: AppColors.textMuted,
      ),
    );
  }
}
