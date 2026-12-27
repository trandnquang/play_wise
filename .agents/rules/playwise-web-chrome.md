---
trigger: glob
globs: "lib/**/*.dart, pubspec.yaml, web/**/*"
description: "Flutter Web (Chrome) compatibility guardrails for PlayWise: blocks mobile-only APIs, handles CheapShark CORS images, and keeps desktop 16:9 layout clean."
---

# PlayWise — Flutter Web (Chrome) Rules

## 1. Forbidden Web-Breaking Code
- NEVER import `dart:io` (`Platform`, `File`, `SocketException`). Use `DioException` for network errors and `kIsWeb` from `package:flutter/foundation.dart` if platform checks are ever needed.
- NEVER add `sqflite` or `flutter_secure_storage` to `pubspec.yaml`. Use `shared_preferences` for local storage on Chrome.

## 2. External Images & Store Links on Chrome
- CheapShark game thumbnails have varied aspect ratios (mostly wide Steam banners) and come from external CDNs:
  - Wrap thumbnails in a consistent `AspectRatio(aspectRatio: 16 / 9)` or fixed container with `BoxFit.cover`.
  - ALWAYS provide both `loadingBuilder` and `errorBuilder` on every `Image.network` (show a clean placeholder icon on CORS or broken link — never a red screen).
- When opening external store deals (`https://www.cheapshark.com/redirect?dealID=<dealID>`), use `url_launcher` with `mode: LaunchMode.externalApplication` / `webOnlyWindowName: '_blank'` so it opens in a new Chrome tab without leaving the presentation app.

## 3. Desktop Chrome Presentation (16:9 Responsive)
- Set `debugShowCheckedModeBanner: false` on `MaterialApp`.
- Use `LayoutBuilder` on `DiscoverScreen` for responsive columns:
  - Width `< 650`: 1–2 columns
  - Width `650..1050`: 3 columns
  - Width `> 1050`: 4 columns
- Wrap forms and single-column screens (`LoginScreen`, `RegisterScreen`, `ProfileScreen`, `GameDetailScreen`) in `Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), ...))` (or 2-column layout on wide screens for `GameDetailScreen`) so content never stretches edge-to-edge awkwardly on a projector.
- Prevent horizontal overflow on cards/rows: wrap dynamic titles in `Expanded`/`Flexible` with `maxLines` and `TextOverflow.ellipsis`.
