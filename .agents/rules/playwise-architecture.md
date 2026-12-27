---
trigger: glob
globs: "lib/**/*.dart, test/**/*.dart"
description: "HUSC 3-layer Flutter architecture, Provider vs setState rules, 4-state async UI order, and Dart 3 hygiene for PlayWise."
---

# PlayWise — Flutter Architecture & Coding Standards

## 1. Folder Structure (Hybrid Core + Feature)
Keep `lib/` clean and flat-by-feature:
- `lib/main.dart`: Minimal entry point (`WidgetsFlutterBinding.ensureInitialized()`, `Supabase.initialize(...)`, `MultiProvider`, `MaterialApp` supporting `ThemeMode` toggle).
- `lib/core/config/supabase_config.dart`: Supabase URL & anon key via `--dart-define` (never hardcode secrets in Git).
- `lib/core/constants/`: `app_colors.dart`, `app_sizes.dart`, `app_strings.dart` (private constructor `ClassName._();`, `static const`).
- `lib/core/theme/app_theme.dart`: Material 3 `darkTheme` (default Modern Dark Slate) & `lightTheme` (for bright projectors).
- `lib/core/services/`:
  - `cheapshark_service.dart` (single shared `Dio` instance + `errorMessage(Object e)`)
  - `supabase_service.dart` (Auth, `profiles`, `wishlist_items` CRUD)
  - `local_prefs_service.dart` (`shared_preferences` for recent searches, currency mode, theme mode)
- `lib/core/utils/price_formatter.dart`: USD / estimated VND formatting with `intl`.
- `lib/core/widgets/`: `error_retry_view.dart`, `empty_state_view.dart`, `game_thumbnail.dart` (HD Steam fallback chain), `store_logo_badge.dart`, `app_shell.dart`.
- `lib/features/auth/`: `providers/auth_notifier.dart`, `screens/splash_screen.dart`, `screens/login_screen.dart`, `screens/register_screen.dart`.
- `lib/features/deals/`: `models/game_deal.dart`, `models/store_info.dart`, `models/game_detail.dart`, `providers/deal_notifier.dart`, `screens/discover_screen.dart`, `screens/game_detail_screen.dart`, `widgets/deal_card.dart`, `widgets/filter_bar.dart`.
- `lib/features/wishlist/`: `models/wishlist_item.dart`, `providers/wishlist_notifier.dart`, `screens/wishlist_screen.dart`, `widgets/target_price_dialog.dart`.
- `lib/features/profile/`: `screens/profile_screen.dart`.

## 2. Strict 3-Layer Separation (20% Grading Rubric)
- **Screens & Widgets (`screens/`, `widgets/`)**:
  - Render UI and handle user interactions ONLY.
  - NEVER `import 'package:dio/dio.dart';` or `import 'package:supabase_flutter/supabase_flutter.dart';`.
  - NEVER parse raw `json['...']`.
- **Providers (`providers/*_notifier.dart` extending `ChangeNotifier`)**:
  - Hold state (`items`, `isLoading`, `error`), call services, call `notifyListeners()` twice (start and finish of async calls).
  - NEVER hold `BuildContext` or call `Navigator` inside a Notifier (return `bool` so the Screen handles navigation).
  - In UI: `context.watch<T>()` inside `build()`; `context.read<T>()` inside callbacks/`initState`.
- **Services (`core/services/`)**:
  - `CheapSharkService`: Single `Dio(BaseOptions(baseUrl: 'https://www.cheapshark.com/api/1.0'))`. Always return typed Dart Models. Translate `DioException` (null response, 400, 401, 404, 429, 500) to Vietnamese via `errorMessage(Object e)`.
  - `SupabaseService`: Translate `AuthException` and `PostgrestException` to friendly Vietnamese messages.
- **Models (`models/*.dart`)**:
  - Plain immutable Dart classes (`final` fields, `required` named constructors).
  - Manual `factory Model.fromJson(Map<String, dynamic> json)` and `Map<String, dynamic> toJson()`.
  - Parse CheapShark string numbers safely with `double.tryParse('${json['salePrice']}') ?? 0.0` and numeric JSON safely with `(json['x'] as num?)?.toDouble() ?? 0.0`.

## 3. State Management Scope
- **Use `Provider` (`ChangeNotifier`) ONLY for 3 shared stores**:
  1. `AuthNotifier`: Current user, profile (`displayName`), currency mode (`USD`/`VND`), theme mode (`dark`/`light`).
  2. `DealNotifier`: Stores map (including store logos), deals list, active filters/sort, search query, recent searches.
  3. `WishlistNotifier`: Saved wishlist items from Supabase + batch-matched live prices from CheapShark.
- **Use `StatefulWidget` + `setState` for single-screen state**:
  - `SplashScreen` (`AnimationController` + `SingleTickerProviderStateMixin`).
  - `GameDetailScreen` (fetches single game detail in `initState()`).
  - `LoginScreen`, `RegisterScreen`, `TargetPriceDialog` (form controllers & local validation).

## 4. Mandatory 4-State Async UI Order (25% Grading Rubric)
Every screen showing async data MUST evaluate states in this exact sequence:
1. `isLoading` -> Loading indicator (clean spinner or lightweight placeholder)
2. `error != null` -> `ErrorRetryView` (Vietnamese message + `FilledButton('Thử lại')`)
3. Data is empty -> `EmptyStateView` (clear Vietnamese empty state)
4. Data ready -> Content (`GridView.builder` / `ListView.builder` + `RefreshIndicator`)

## 5. Dart 3 & Lifecycle Hygiene
- Use `const` constructors everywhere possible; never hardcode colors/spacing outside `AppColors`/`AppSizes`.
- Avoid `!` (null assertion); prefer `?.` and `??`.
- Guard every `setState()` or `Navigator` call after an `await` with `if (!mounted) return;`.
- Dispose every `TextEditingController`, `AnimationController`, `ScrollController`, and `StreamSubscription` in `dispose()`.
- Disable submit buttons while loading (`onPressed: isLoading ? null : _onSubmit`).
