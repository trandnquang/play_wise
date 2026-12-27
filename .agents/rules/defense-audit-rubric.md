---
trigger: manual
description: "Final exam audit checklist matching HUSC Mobile Dev grading rubric. Invoke manually via @defense-audit-rubric before presentation."
---

# PlayWise — Final Defense Audit Rubric

Inspect the codebase and produce a concise Pass/Fail table with exact file paths and line numbers:

1. **Strict 3-Layer Separation (20%)**:
   - Search `lib/features/**/screens/` and `lib/features/**/widgets/` for `package:dio/dio.dart`, `package:supabase_flutter`, or `json[`. Must be 0 matches.
   - Search `lib/features/**/providers/` for `Navigator` or `BuildContext`. Must be 0 matches.
2. **4-State Async Coverage (25%)**:
   - Verify `DiscoverScreen`, `GameDetailScreen`, and `WishlistScreen` check states in exact order: `isLoading` -> `error != null` (Vietnamese + Retry button) -> empty -> data.
3. **Real Data & Auth Completeness (45%)**:
   - Verify `Future.wait()` is used to fetch `/stores` + `/deals` concurrently.
   - Verify `WishlistNotifier` uses batch `GET /games?ids=...` (no per-item API loop).
   - Verify Supabase Auth login, register, logout, and `wishlist_items` full CRUD (Create, Read, Update target/note, Delete) work with Vietnamese error messages.
4. **Chrome Web & Lifecycle Safety**:
   - Search `lib/` for `dart:io` and `pubspec.yaml` for `sqflite`. Must be 0 matches.
   - Verify every `Image.network` has `loadingBuilder` and `errorBuilder`.
   - Verify every `AnimationController` / `TextEditingController` has `.dispose()`, and every async `State` method guards `if (!mounted) return;`.
5. **Code Quality & Tests**:
   - Flag any `build()` > 150 lines or hardcoded secrets (Supabase keys must not be committed directly if avoidable, or clearly isolated in config).
   - Run `dart analyze` (must be 0 errors/warnings) and `flutter test` (all unit tests pass).
