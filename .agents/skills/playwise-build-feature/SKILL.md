---
name: playwise-build-feature
description: Builds a PlayWise feature end-to-end following the HUSC 3-layer architecture (Model -> Service -> Provider/setState -> 4-state Modern Material 3 Chrome UI -> Verify & Unit Test). Use when implementing Auth/Splash, Discover/Deals, Game Detail, or Profile. Do NOT use for initial project setup (use playwise-bootstrap) or oral defense prep (use playwise-defense-prep).
---

# Build PlayWise Feature (5-Step Standard Flow)

Follow these 5 steps strictly in order. Never mix UI with `Dio`, `Supabase`, or raw JSON.

## Step 1: Model (`models/*.dart`)
- Create immutable Dart classes (`final` fields, `required` named constructor).
- Write manual `factory Model.fromJson(Map<String, dynamic> json)` and `toJson()`.
- For CheapShark fields, parse numeric strings safely (`double.tryParse('${json['salePrice']}') ?? 0.0`).
- Include HD cover helpers (`steamAppId`, `coverCandidates`, `preferredThumbUrl`) and store logo URL getters where relevant.

## Step 2: Service (`core/services/*.dart`)
- Add typed methods to `CheapSharkService` (single shared `Dio`, NEVER set `User-Agent` header), `SupabaseService`, or `LocalPrefsService`.
- Parse JSON inside the service and return typed Models only.
- Use `Future.wait()` when two independent requests can run in parallel (e.g., `/stores` + `/deals`).
- Translate all `DioException`, `AuthException`, and `PostgrestException` errors into clear Vietnamese strings.

## Step 3: State (`providers/*_notifier.dart` — Shared State Only)
- If shared across screens (`AuthNotifier`, `DealNotifier`, `WishlistNotifier`):
  - Extend `ChangeNotifier` with data, `bool isLoading = false`, `String? error`.
  - Call `notifyListeners()` before and after async work.
  - Register in `MultiProvider` inside `lib/main.dart`.
  - Never call `Navigator` inside a Notifier; return `bool` instead.
- If single-screen ephemeral state (`SplashScreen`, `GameDetailScreen`, forms/dialogs):
  - Skip Notifier and use `StatefulWidget` + `setState` in Step 4.

## Step 4: Modern Material 3 Chrome UI (`screens/` & `widgets/`)
- Strictly follow `playwise-design-system.md` (Modern Dark Slate + Light tokens, `Plus Jakarta Sans`, `FontFeature.tabularFigures()` on prices, `lucide_icons_flutter`, zero nested Cards).
- Reuse `GameThumbnail` (HD Steam cover fallback) and `StoreLogoBadge` (store logos).
- Keep `build()` under ~120 lines by extracting cards, filter chips, and dialogs into `widgets/`.
- Implement the mandatory 4-state check in exact order:
  1. `isLoading` -> Loading indicator
  2. `error != null` -> `ErrorRetryView(message: ..., onRetry: ...)`
  3. Empty -> `EmptyStateView(...)`
  4. Data -> Responsive `LayoutBuilder` layout + `RefreshIndicator`
- Guard every async `setState` / `Navigator` with `if (!mounted) return;`, and dispose all controllers.

## Step 5: Verify & Unit Test
- Add or update focused unit tests in `test/` for `fromJson`, HD cover candidate resolution, price formatting, or target-price matching when touching models/helpers.
- Run `dart analyze` and `flutter test`. Fix all issues before reporting completion.
