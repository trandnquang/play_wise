---
name: playwise-build-feature
description: Builds a PlayWise feature end-to-end following the HUSC 3-layer architecture (Model -> Service -> Provider/setState -> 4-state Chrome-responsive UI -> Verify & Unit Test). Use when implementing Discover/Deals, Game Detail, Auth/Splash, Profile, or UI components. Do NOT use for initial project setup (use playwise-bootstrap) or oral defense prep (use playwise-defense-prep).
---

# Build PlayWise Feature (5-Step Standard Flow)

Follow these 5 steps strictly in order. Never mix UI with `Dio` or raw JSON.

## Step 1: Model (`models/*.dart`)
- Create immutable Dart classes (`final` fields, `required` named constructor).
- Write manual `factory Model.fromJson(Map<String, dynamic> json)` and `toJson()`.
- For CheapShark fields, parse numeric strings safely (`double.tryParse('${json['salePrice']}') ?? 0.0`).
- Add clean computed getters (e.g., `savingsPercent`, `isTargetReached`, `priceSavedSinceAdded`).

## Step 2: Service (`core/services/*.dart`)
- Add typed methods to `CheapSharkService` (single shared `Dio`) or `SupabaseService` or `LocalPrefsService`.
- Parse JSON inside the service and return typed Models only.
- Use `Future.wait()` when two independent requests can run in parallel (e.g., `/stores` + `/deals`).
- Map all network/API/Auth exceptions to clear Vietnamese strings via `errorMessage(Object e)`.

## Step 3: State (`providers/*_notifier.dart` — Shared State Only)
- If shared across screens (`AuthNotifier`, `DealNotifier`, `WishlistNotifier`):
  - Extend `ChangeNotifier` with data, `bool isLoading = false`, `String? error`.
  - Call `notifyListeners()` before and after async work.
  - Register in `MultiProvider` inside `lib/main.dart`.
  - Never call `Navigator` inside a Notifier; return `bool` instead.
- If single-screen ephemeral state (`SplashScreen`, `GameDetailScreen`, forms/dialogs):
  - Skip Notifier and use `StatefulWidget` + `setState` in Step 4.

## Step 4: Responsive Chrome UI (`screens/` & `widgets/`)
- Keep screens readable (<120 lines per `build()`); extract cards, rows, and dialogs into `widgets/`.
- Implement the mandatory 4-state check in exact order:
  1. `isLoading` -> `CircularProgressIndicator`
  2. `error != null` -> `ErrorRetryView(message: ..., onRetry: ...)`
  3. Empty -> `EmptyStateView(...)`
  4. Data -> Responsive `LayoutBuilder` grid/list + `RefreshIndicator`
- Use `AppColors`, `AppSizes`, `PriceFormatter`, and Vietnamese domain labels from `playwise-domain-spec.md`.
- Guard every async `setState` / `Navigator` with `if (!mounted) return;`, and dispose all controllers.

## Step 5: Verify & Unit Test
- Add or update focused unit tests in `test/` for `fromJson`, price formatting, or target-price logic when touching models/business helpers.
- Run `dart analyze` and `flutter test`. Fix all issues before reporting completion.
