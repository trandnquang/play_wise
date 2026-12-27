---
trigger: glob
globs: "lib/**/*.dart, pubspec.yaml, web/**/*"
description: "Flutter Web (Chrome) compatibility guardrails for PlayWise: blocks mobile-only APIs and User-Agent overrides, enforces Steam HD image fallback and store logos."
---

# PlayWise — Flutter Web (Chrome) Rules

## 1. Forbidden Web-Breaking Code
- NEVER import `dart:io` (`Platform`, `File`, `SocketException`). Use `DioException` for network errors and `kIsWeb` from `package:flutter/foundation.dart` only if needed.
- NEVER add `sqflite` or `flutter_secure_storage` to `pubspec.yaml`. Use `shared_preferences`.
- NEVER manually set a `User-Agent` header in `Dio` `BaseOptions` or requests — browsers forbid JS from overriding `User-Agent` and log console errors on Chrome.

## 2. HD Game Cover & Store Logo Rules on Chrome
- **HD Cover Fallback Chain (`lib/core/widgets/game_thumbnail.dart`)**:
  - CheapShark's default `thumb` is low-res (~120px wide) and looks blurry on desktop Chrome.
  - Whenever `steamAppID` is non-null and non-empty, resolve image URLs in this exact fallback order:
    1. `https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/$steamAppID/capsule_616x353.jpg` (crisp HD 16:9-like cover)
    2. `https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/$steamAppID/header.jpg` (460x215 fallback)
    3. CheapShark's `thumb` URL
    4. Clean dark/neutral placeholder container with `LucideIcons.gamepad2`
  - Wrap covers in `AspectRatio(aspectRatio: 16 / 9)` with `BoxFit.cover`.
- **Store Logos (`lib/core/widgets/store_logo_badge.dart`)**:
  - CheapShark `GET /stores` returns relative image paths (e.g., `/img/stores/logos/0.png`, `/img/stores/icons/0.png`). Always prepend `https://www.cheapshark.com`.
  - Render inside a `20x20`–`24x24` rounded container with `errorBuilder` fallback to store initials/icon.
- **CORS Safety on Chrome**:
  - ALWAYS provide both `loadingBuilder` and `errorBuilder` on every `Image.network` (never allow a red error screen).
  - On Flutter SDK `>= 3.29`, pass `webHtmlElementStrategy: WebHtmlElementStrategy.fallback` (with `headers: null`) to `Image.network` so Chrome automatically falls back to an HTML `<img>` element if CanvasKit hits a CORS block. If the local Flutter SDK is `3.24–3.27` and lacks this parameter, omit it and rely on the fallback URL chain + `errorBuilder`.

## 3. Store Links & Desktop Chrome 16:9 Presentation
- Open external store deals (`https://www.cheapshark.com/redirect?dealID=<dealID>`) using `url_launcher` with `webOnlyWindowName: '_blank'` so it opens in a new Chrome tab without closing the presentation app.
- Set `debugShowCheckedModeBanner: false` on `MaterialApp`.
- Use `LayoutBuilder` on `DiscoverScreen` (centered within `maxWidth: 1280`):
  - Width `< 640`: 1–2 columns
  - Width `640..1024`: 3 columns
  - Width `> 1024`: 4 columns
- Wrap forms (`LoginScreen`, `RegisterScreen`, `ProfileScreen`) in `Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), ...))`.
- On `GameDetailScreen`, use a 2-column layout on wide Chrome (`> 900px`: HD cover + Historical Low card on left, Store Comparison Table on right) and single-column on narrow viewports.
