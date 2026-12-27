import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../auth/screens/login_screen.dart';
import '../../wishlist/providers/wishlist_notifier.dart';

/// Tab 3 — Tài khoản, thống kê theo dõi, đổi tên hiển thị, tiền tệ USD/VND và Sáng/Tối.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _onEditDisplayName(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đổi tên hiển thị'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Tên hiển thị mới',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: (value) {
              if ((value?.trim() ?? '').isEmpty) {
                return 'Vui lòng nhập tên hiển thị.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (!mounted || newName == null || newName == currentName) return;

    final auth = context.read<AuthNotifier>();
    final success = await auth.updateDisplayName(newName);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã cập nhật tên hiển thị thành "$newName".'
              : (auth.error ?? 'Không thể cập nhật tên hiển thị.'),
        ),
      ),
    );
  }

  Future<void> _onSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất khỏi PlayWise?'),
        content: const Text(
          'Bạn vẫn có thể tiếp tục khám phá ưu đãi bằng Chế độ Khách bất cứ lúc nào.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    context.read<WishlistNotifier>().clear();
    await context.read<AuthNotifier>().signOut();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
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
    final profile = auth.profile;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabProfile)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            children: [
              _buildUserHeaderCard(context, auth, profile?.displayName, profile?.email),
              const SizedBox(height: AppSizes.paddingM),
              _buildStatsRow(
                totalTracked: wishlist.items.length,
                targetReached: wishlist.targetReachedCount,
                isAuthenticated: auth.isAuthenticated,
              ),
              const SizedBox(height: AppSizes.paddingM),
              _buildPreferencesCard(context, auth),
              const SizedBox(height: AppSizes.paddingL),
              if (auth.isAuthenticated)
                OutlinedButton.icon(
                  onPressed: auth.isLoading ? null : _onSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Đăng xuất'),
                )
              else
                FilledButton.icon(
                  onPressed: _openLogin,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Đăng nhập / Tạo tài khoản'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserHeaderCard(
    BuildContext context,
    AuthNotifier auth,
    String? displayName,
    String? email,
  ) {
    final name = displayName ?? 'Khách PlayWise';
    final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'P';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    auth.isAuthenticated
                        ? (email ?? '')
                        : 'Đang dùng Chế độ Khách (chưa đồng bộ đám mây)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (auth.isAuthenticated)
              IconButton(
                tooltip: 'Đổi tên hiển thị',
                icon: const Icon(Icons.edit_outlined),
                onPressed: auth.isLoading ? null : () => _onEditDisplayName(name),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow({
    required int totalTracked,
    required int targetReached,
    required bool isAuthenticated,
  }) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.favorite_outline_rounded,
            iconColor: AppColors.primary,
            label: 'Game đang theo dõi',
            value: isAuthenticated ? '$totalTracked' : '—',
          ),
        ),
        const SizedBox(width: AppSizes.paddingM),
        Expanded(
          child: _StatCard(
            icon: Icons.notifications_active_outlined,
            iconColor: AppColors.success,
            label: 'Đã chạm giá mục tiêu',
            value: isAuthenticated ? '$targetReached' : '—',
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesCard(BuildContext context, AuthNotifier auth) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.currency_exchange_rounded),
            title: const Text('Đơn vị tiền tệ hiển thị'),
            subtitle: Text(
              auth.currencyMode == 'VND'
                  ? 'Ước tính VND (~25.000 ₫ / 1 USD)'
                  : 'Hiển thị trực tiếp theo USD (\$)',
            ),
            trailing: SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment<String>(value: 'USD', label: Text('USD')),
                ButtonSegment<String>(value: 'VND', label: Text('VND')),
              ],
              selected: <String>{auth.currencyMode},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  auth.setCurrencyMode(selection.first);
                }
              },
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              auth.isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
            ),
            title: const Text('Giao diện nền tối'),
            subtitle: Text(
              auth.isDarkMode
                  ? 'Đang bật chế độ Tối (Dark Slate)'
                  : 'Đang bật chế độ Sáng',
            ),
            value: auth.isDarkMode,
            onChanged: (value) => auth.setDarkMode(value),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
