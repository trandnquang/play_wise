---
name: playwise-supabase-sync
description: Implements and troubleshoots PlayWise Supabase integration (Auth, profiles, wishlist_items CRUD, RLS policies) and CheapShark batch price-matching (GET /games?ids=...). Use when setting up Supabase tables, writing SupabaseService, or building WishlistNotifier target-price comparison.
---

# PlayWise — Supabase & Batch Price-Matching Workflow

Use this skill when connecting PlayWise to Supabase or implementing the Wishlist target-price matcher.

## 1. Schema & RLS Contract
Verify Supabase has only 2 tables defined in `supabase/schema.sql`:
- `profiles (id, display_name, currency_mode, updated_at)` with RLS `auth.uid() = id`.
- `wishlist_items (id, user_id, game_id, title, thumb_url, saved_price, target_price, note, created_at)` with `UNIQUE (user_id, game_id)` and RLS `auth.uid() = user_id`.
- Ensure a Postgres trigger (or upsert on signup) creates a `profiles` row whenever a user registers.

## 2. SupabaseService Patterns (`lib/core/services/supabase_service.dart`)
- Keep all `Supabase.instance.client` calls strictly inside `SupabaseService`.
- Auth methods: `signIn(email, password)`, `signUp(email, password, displayName)`, `signOut()`, `currentUser`.
- Profile methods: `getProfile(userId)`, `updateProfile({displayName, currencyMode})`.
- Wishlist CRUD:
  - `getWishlist()`: `.from('wishlist_items').select().order('created_at', ascending: false)`
  - `upsertWishlistItem(WishlistItem item)`: insert/update with `onConflict: 'user_id,game_id'` so saving an existing game cleanly updates its `target_price` & `note` without throwing duplicate errors.
  - `updateWishlistItem(String id, {required double targetPrice, String? note})`
  - `deleteWishlistItem(String id)`
- Translate `AuthException` (invalid credentials, email already registered, weak password) and `PostgrestException` into natural Vietnamese.

## 3. Anti-429 Batch Price Matching (`WishlistNotifier`)
When loading Tab 2 (`Theo dõi`):
1. Fetch `wishlist_items` from `SupabaseService.getWishlist()`.
2. If empty, finish immediately (0 CheapShark calls).
3. Collect all `gameId`s into a comma-separated string and issue **1 single request** to `CheapSharkService.getBatchPrices(gameIds)` (`GET /games?ids=id1,id2,...`).
4. Merge live cheapest price into each `WishlistItem`, compute `isTargetReached = currentPrice <= targetPrice`, and sort reached items to the top.
5. If CheapShark fails while Supabase succeeded, still display the saved wishlist snapshot with a subtle non-blocking Vietnamese warning banner instead of wiping the screen.

## 4. Verification
- Run `dart analyze` and verify `screens/` has 0 direct Supabase calls.
