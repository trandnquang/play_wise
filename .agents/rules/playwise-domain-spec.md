---
trigger: model_decision
description: "PlayWise business logic, CheapShark API v1.0 endpoints, Supabase 2-table schema with RLS, and Vietnamese UI terminology. Consult when designing models, services, queries, or UI copy."
---

# PlayWise — Domain Specification & Contracts

## 1. Product Positioning
- PlayWise is a PC game deal aggregator & target-price tracker (like Websosanh/Skyscanner for PC games).
- **Guest Mode**: Unauthenticated users can freely browse, search, filter, and inspect game details on Tab 1 (`Khám phá`). Login is required only when saving to Wishlist or opening Tab 2 (`Theo dõi`).

## 2. CheapShark API v1.0 (`https://www.cheapshark.com/api/1.0`)
- `GET /stores`: Fetch once at startup (via `Future.wait` alongside `/deals`) and cache in memory to map `storeID` -> `storeName` (e.g., `1`=Steam, `7`=GOG, `11`=Humble Store, `15`=Fanatical, `25`=Epic Games Store).
- `GET /deals`: Query params: `pageSize=24`, `onSale=1`, optional `title`, `storeID`, `upperPrice`, `sortBy` (`DealRating`, `Savings`, `Price`, `Metacritic`).
  - IMPORTANT: Numeric fields (`salePrice`, `normalPrice`, `savings`, `metacriticScore`, `steamRatingPercent`, `dealRating`) are returned as **Strings** — always parse with `double.tryParse`.
- `GET /games?id={gameID}`: Used by `GameDetailScreen` (`setState`). Returns `info`, `cheapestPriceEver` (`price`, `date` Unix timestamp in seconds), and `deals` list across stores.
- `GET /games?ids={id1,id2,...}`: **Batch endpoint** used by `WishlistNotifier` to fetch current lowest prices for ALL saved wishlist games in **1 single HTTP request** (never loop per game — avoids HTTP 429).
- Redirect link to store: `https://www.cheapshark.com/redirect?dealID={dealID}`.

## 3. Supabase Cloud Schema (PostgreSQL + RLS)
Only 2 tables store user-specific data (never duplicate CheapShark catalog into DB):
1. `profiles`:
   - `id uuid PK references auth.users(id) on delete cascade`
   - `display_name text not null`
   - `currency_mode text not null default 'USD'` (`'USD'` or `'VND'`)
   - `updated_at timestamptz default now()`
2. `wishlist_items`:
   - `id uuid PK default gen_random_uuid()`
   - `user_id uuid not null references auth.users(id) on delete cascade`
   - `game_id text not null`
   - `title text not null`
   - `thumb_url text not null default ''`
   - `saved_price numeric(10,2) not null`
   - `target_price numeric(10,2) not null`
   - `note text`
   - `created_at timestamptz default now()`
   - Constraint: `unique (user_id, game_id)`
- **RLS**: Enabled on both tables (`auth.uid() = id` for `profiles`, `auth.uid() = user_id` for `wishlist_items`).

## 4. Target-Price Matching Logic (Tab 2 — Theo dõi)
- Match each `WishlistItem` with live cheapest price from `GET /games?ids=...`.
- `isTargetReached`: `currentPrice != null && currentPrice <= targetPrice`.
- Sort wishlist so `isTargetReached == true` items appear at the top with a green badge `"Đã chạm giá mục tiêu!"`.
- Calculate price delta since saved: `savedPrice - currentPrice`.

## 5. Vietnamese UI Glossary (Avoid Niche Gaming Jargon)
Use lecturer-friendly Vietnamese labels everywhere in UI:
- `Normal Price` -> `Giá gốc`
- `Sale Price` -> `Giá đang giảm`
- `Savings` -> `Tiết kiệm X%`
- `Metacritic` -> `Điểm chuyên gia`
- `Steam Rating` -> `Đánh giá người mua`
- `Historical Low` -> `Giá thấp nhất lịch sử`
- `Target Price` -> `Mức giá mục tiêu`
- `Go to Store` -> `Đến cửa hàng`
