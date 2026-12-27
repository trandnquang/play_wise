---
trigger: model_decision
description: "PlayWise business logic, CheapShark API v1.0 endpoints, Steam HD cover & store logo resolution, Supabase 2-table schema with RLS, and Vietnamese UI glossary."
---

# PlayWise — Domain Specification & Contracts

## 1. Product Positioning
- PlayWise is a PC game deal aggregator & target-price tracker (like Websosanh/Skyscanner for PC games).
- **Guest Mode**: Unauthenticated users can freely browse, search, filter, and inspect game details on Tab 1 (`Khám phá`). Login is required only when saving to Wishlist or opening Tab 2 (`Theo dõi`).

## 2. CheapShark API v1.0 (`https://www.cheapshark.com/api/1.0`)
- `GET /stores`: Fetch once at startup via `Future.wait` alongside `/deals` and cache in `DealNotifier`.
  - Fields used: `storeID`, `storeName`, `isActive`, `images.logo`, `images.icon`.
  - Full logo URL: `'https://www.cheapshark.com${images['logo']}'`.
- `GET /deals`: Query params: `pageSize=24`, `onSale=1`, optional `title`, `storeID`, `upperPrice`, `sortBy` (`DealRating`, `Savings`, `Price`, `Metacritic`).
  - Fields used: `dealID`, `gameID`, `title`, `storeID`, `salePrice`, `normalPrice`, `savings`, `metacriticScore`, `steamRatingPercent`, `steamAppID`, `thumb`.
  - IMPORTANT: Numeric fields are returned as **Strings** — always parse with `double.tryParse`.
- `GET /games?id={gameID}`: Used by `GameDetailScreen` (`setState`). Returns `info` (`title`, `steamAppID`, `thumb`), `cheapestPriceEver` (`price`, `date` Unix timestamp in seconds), and `deals` list across stores (`storeID`, `dealID`, `price`, `retailPrice`, `savings`).
- `GET /games?ids={id1,id2,...}`: **Batch endpoint** used by `WishlistNotifier` to fetch current lowest prices for ALL saved wishlist games in **1 single HTTP request** (never loop per game — avoids HTTP 429).
- Redirect link to store: `https://www.cheapshark.com/redirect?dealID={dealID}`.

## 3. HD Image Resolution Helper
- Provide a clean helper on `GameDeal`, `GameDetail`, and `WishlistItem`:
  - `List<String> get coverCandidates`: if `steamAppID` is non-empty, return `[capsule_616x353, header, thumb]`; else `[thumb]`.
  - `String get preferredThumbUrl`: first non-empty candidate (saved into Supabase `wishlist_items.thumb_url` alongside `steam_app_id`).

## 4. Supabase Cloud Schema (PostgreSQL + RLS — Only 2 Tables)
Never duplicate CheapShark catalog into DB; store user-owned records only:
1. `profiles`: `id (uuid PK FK auth.users)`, `display_name (text)`, `currency_mode ('USD'|'VND')`, `updated_at`.
2. `wishlist_items`: `id (uuid PK)`, `user_id (uuid FK auth.users)`, `game_id (text)`, `steam_app_id (text?)`, `title (text)`, `thumb_url (text)`, `saved_price (numeric)`, `target_price (numeric)`, `note (text?)`, `created_at`. Constraint: `unique (user_id, game_id)`.
- **RLS**: Enabled on both tables (`auth.uid() = id` for `profiles`, `auth.uid() = user_id` for `wishlist_items`).

## 5. Target-Price Matching Logic (Tab 2 — Theo dõi)
- Match each `WishlistItem` with live cheapest price from `GET /games?ids=...`.
- `isTargetReached`: `currentPrice != null && currentPrice <= targetPrice`.
- Sort wishlist so `isTargetReached == true` items appear at the top with an emerald badge `"Đã chạm giá mục tiêu!"`.
- Calculate savings since added: `savedPrice - currentPrice`.

## 6. Vietnamese UI Glossary (Lecturer-Friendly)
- `Normal Price` -> `Giá gốc`
- `Sale Price` -> `Giá đang giảm`
- `Savings` -> `Tiết kiệm X%`
- `Metacritic` -> `Điểm chuyên gia`
- `Steam Rating` -> `Đánh giá người mua`
- `Historical Low` -> `Giá thấp nhất lịch sử`
- `Target Price` -> `Mức giá mục tiêu`
- `Go to Store` -> `Đến cửa hàng`
