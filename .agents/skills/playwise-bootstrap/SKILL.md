---
name: playwise-bootstrap
description: Bootstraps the PlayWise Flutter Web project skeleton (pubspec packages, core constants/theme/formatters, Supabase config, and AppShell). Invoke manually with /playwise-bootstrap at project start. Do NOT use for adding individual features (use playwise-build-feature instead).
disable-model-invocation: true
---

# Bootstrap PlayWise Project Skeleton

Execute these steps in order to initialize a clean, zero-bloat foundation for `play_wise`.

## Steps
1. **Verify Environment & Dependencies**:
   - Confirm `pubspec.yaml` uses Dart SDK `>=3.4.0 <4.0.0` and includes only the approved stack:
     - `dio`, `provider`, `supabase_flutter`, `shared_preferences`, `intl`, `url_launcher`.
   - Ensure NO `sqflite`, `freezed`, `build_runner`, `flutter_bloc`, or `flutter_riverpod`.
2. **Create `lib/core/` Foundation**:
   - `lib/core/config/supabase_config.dart`: Read `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `String.fromEnvironment(...)` with clear helper check `isConfigured`.
   - `lib/core/constants/app_colors.dart`: Cohesive Material 3 palette (primary indigo/blue, accent orange for sale price, success green for target reached, error red, neutral light surfaces). Private constructor `AppColors._();`.
   - `lib/core/constants/app_sizes.dart`: Standard paddings (`paddingXS/S/M/L`), radii (`radiusS/M/L`), max content width (`maxContentWidth = 1200`, `maxFormWidth = 480`).
   - `lib/core/constants/app_strings.dart`: App name (`PlayWise`), tab labels (`Khám phá`, `Theo dõi`, `Tài khoản`), common Vietnamese labels.
   - `lib/core/theme/app_theme.dart`: Material 3 `ThemeData` with `useMaterial3: true` and `ColorScheme.fromSeed(seedColor: AppColors.primary)`.
   - `lib/core/utils/price_formatter.dart`: Formats USD (`$14.99`) and estimated VND (`~375.000 ₫`, using `intl` `NumberFormat` and constant exchange rate `25000`), plus discount percentage formatting (`-75%`).
   - `lib/core/widgets/error_retry_view.dart`, `empty_state_view.dart`, `game_thumbnail.dart` (consistent 16:9 `Image.network` with `loadingBuilder` + `errorBuilder`).
3. **Create `lib/core/widgets/app_shell.dart` & `lib/main.dart`**:
   - `AppShell` with Material 3 `NavigationBar` (3 destinations: Khám phá, Theo dõi with target-reached badge, Tài khoản).
   - Minimal `lib/main.dart` initializing `WidgetsFlutterBinding.ensureInitialized()`, `Supabase.initialize(...)`, and `MultiProvider`.
4. **Verify**:
   - Run `dart analyze` and confirm 0 errors/warnings.
   - Report created files concisely in Vietnamese.
