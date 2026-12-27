import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/constants/app_strings.dart';
import 'core/services/cheapshark_service.dart';
import 'core/services/local_prefs_service.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_notifier.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/deals/providers/deal_notifier.dart';
import 'features/wishlist/providers/wishlist_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }

  runApp(const PlayWiseApp());
}

class PlayWiseApp extends StatelessWidget {
  const PlayWiseApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalPrefsService>(create: (_) => LocalPrefsService()),
        Provider<SupabaseService>(create: (_) => SupabaseService()),
        Provider<CheapSharkService>(create: (_) => CheapSharkService()),
        ChangeNotifierProvider<AuthNotifier>(
          create: (context) => AuthNotifier(
            supabaseService: context.read<SupabaseService>(),
            localPrefsService: context.read<LocalPrefsService>(),
          ),
        ),
        ChangeNotifierProvider<DealNotifier>(
          create: (context) => DealNotifier(
            cheapSharkService: context.read<CheapSharkService>(),
            localPrefsService: context.read<LocalPrefsService>(),
          ),
        ),
        ChangeNotifierProvider<WishlistNotifier>(
          create: (context) => WishlistNotifier(
            supabaseService: context.read<SupabaseService>(),
            cheapSharkService: context.read<CheapSharkService>(),
          ),
        ),
      ],
      child: Consumer<AuthNotifier>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: auth.themeMode,
            home: home ?? const SplashScreen(),
          );
        },
      ),
    );
  }
}
