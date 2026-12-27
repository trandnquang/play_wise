import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_notifier.dart';
import '../../features/deals/screens/discover_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/wishlist/providers/wishlist_notifier.dart';
import '../../features/wishlist/screens/wishlist_screen.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// Khung điều hướng chính 3 tab (Khám phá, Theo dõi, Tài khoản) theo chuẩn Material 3.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.discoverScreen,
    this.wishlistScreen,
    this.profileScreen,
    this.targetReachedCount,
  });

  final Widget? discoverScreen;
  final Widget? wishlistScreen;
  final Widget? profileScreen;

  /// Ghi đè số lượng game chạm giá mục tiêu (dùng trong test); mặc định đọc từ `WishlistNotifier`.
  final int? targetReachedCount;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthNotifier>();
      if (auth.isAuthenticated) {
        context.read<WishlistNotifier>().loadWishlist();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final badgeCount =
        widget.targetReachedCount ??
        context.watch<WishlistNotifier>().targetReachedCount;

    final pages = <Widget>[
      widget.discoverScreen ?? const DiscoverScreen(),
      widget.wishlistScreen ?? const WishlistScreen(),
      widget.profileScreen ?? const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: AppStrings.tabDiscover,
          ),
          NavigationDestination(
            icon: _WishlistBadgeIcon(
              count: badgeCount,
              icon: Icons.favorite_outline,
            ),
            selectedIcon: _WishlistBadgeIcon(
              count: badgeCount,
              icon: Icons.favorite,
            ),
            label: AppStrings.tabWishlist,
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: AppStrings.tabProfile,
          ),
        ],
      ),
    );
  }
}

class _WishlistBadgeIcon extends StatelessWidget {
  const _WishlistBadgeIcon({
    required this.count,
    required this.icon,
  });

  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      backgroundColor: AppColors.success,
      child: Icon(icon),
    );
  }
}
