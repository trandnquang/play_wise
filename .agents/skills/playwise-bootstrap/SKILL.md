---
name: playwise-bootstrap
description: Bootstraps the PlayWise Flutter Web project skeleton (approved packages, Modern Dark Slate + Light Material 3 theme, HD Steam GameThumbnail, StoreLogoBadge, PriceFormatter, AppShell, main.dart). Invoke manually with /playwise-bootstrap at project start.
disable-model-invocation: true
---

# Bootstrap PlayWise Project Skeleton

Execute these steps in order to initialize a clean, zero-bloat, non-slop foundation for `play_wise`.

## Steps
1. **Verify Environment & Dependencies**:
   - Check local Flutter SDK version (`flutter --version`) to know whether `WebHtmlElementStrategy.fallback` (>= 3.29) is supported.
   - Confirm `pubspec.yaml` uses Dart SDK `>=3.4.0 <4.0.0` and includes ONLY the approved stack:
     - `dio`, `provider`, `supabase_flutter`, `shared_preferences`, `intl`, `url_launcher`, `google_fonts`, `lucide_icons_flutter`.
   - Ensure NO `sqflite`, `freezed`, `build_runner`, `flutter_bloc`, `flutter_riverpod`, or `shadcn_ui`.
2. **Create `lib/core/` Foundation**:
   - `lib/core/config/supabase_config.dart`: Read `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `String.fromEnvironment(...)` with helper `bool get isConfigured`.
   - `lib/core/constants/app_colors.dart`: Exact Dark Slate + Light mode tokens from `playwise-design-system.md`. Private constructor `AppColors._();`.
   - `lib/core/constants/app_sizes.dart`: Spacing (`4, 8, 12, 16, 24, 32`), radii (`8, 10, 12`), max widths (`maxContentWidth = 1280`, `maxFormWidth = 520`).
   - `lib/core/constants/app_strings.dart`: App name (`PlayWise`), tab labels (`Khám phá`, `Theo dõi`, `Tài khoản`), Vietnamese UI glossary labels.
   - `lib/core/theme/app_theme.dart`: Material 3 `darkTheme` (default) and `lightTheme` using `GoogleFonts.plusJakartaSansTextTheme`, flat `CardThemeData` (`elevation: 0`, `1px` border, `radius: 12`), clean `InputDecorationTheme`, and `NavigationBarThemeData`.
   - `lib/core/utils/price_formatter.dart`: Formats USD (`$14.99`) and estimated VND (`~375.000 ₫` using `intl` `NumberFormat` and rate `25000`), plus discount percentage (`-75%`).
   - `lib/core/widgets/game_thumbnail.dart`: Reusable `16:9` widget implementing the HD cover fallback chain (`capsule_616x353.jpg` -> `header.jpg` -> `thumb` -> `LucideIcons.gamepad2` placeholder) with `loadingBuilder`, `errorBuilder`, and `WebHtmlElementStrategy.fallback` (if SDK >= 3.29).
   - `lib/core/widgets/store_logo_badge.dart`: Renders CheapShark store logo (`https://www.cheapshark.com<path>`) inside a clean `20x20`–`24x24` badge with `errorBuilder` fallback.
   - `lib/core/widgets/error_retry_view.dart` & `empty_state_view.dart`.
3. **Create `lib/core/widgets/app_shell.dart` & `lib/main.dart`**:
   - `AppShell` with Material 3 `NavigationBar` (3 destinations with Lucide icons: Khám phá, Theo dõi with target-reached count badge, Tài khoản).
   - Minimal `lib/main.dart` initializing `WidgetsFlutterBinding.ensureInitialized()`, `Supabase.initialize(...)` (guarded if keys are empty with clear setup notice), and `MultiProvider` driving `MaterialApp(themeMode: ..., theme: AppTheme.lightTheme, darkTheme: AppTheme.darkTheme)`.
4. **Verify**:
   - Run `dart analyze` and confirm 0 errors/warnings.
   - Report created files concisely in Vietnamese.
