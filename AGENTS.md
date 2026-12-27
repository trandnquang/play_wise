# PlayWise — Project Constitution

## 1. Identity & Target
- **Project**: `play_wise` (PlayWise) — PC game deal aggregator, store price comparator, and target-price tracker.
- **Target Runtime**: Flutter Web on **Google Chrome** (`flutter run -d chrome`) for live university final defense (HUSC Mobile Dev course, Flutter 3.24+ / Dart 3.4+).
- **Data Stack**: CheapShark Public API v1.0 (via `dio`) + Supabase Auth & PostgreSQL (`supabase_flutter`) + `shared_preferences`.

## 2. Core Engineering Philosophy (Anti-Bloat)
- **Human-first code**: Concise, readable, easy for a student to explain line-by-line orally.
- **Strictly Forbidden**:
  - NO Clean Architecture 5-layer boilerplate, BLoC, Riverpod, GetX, `get_it`.
  - NO code generation (`freezed`, `json_serializable`, `build_runner`).
  - NO mobile-only APIs (`dart:io`, `sqflite`, `flutter_secure_storage`, camera/QR/GPS/FCM).
  - NO out-of-scope features (shopping cart, payment checkout, background push notifications, admin CMS, social comments).
- **Approved Packages Only**: `dio`, `provider`, `supabase_flutter`, `shared_preferences`, `intl`, `url_launcher`, `go_router` (optional, standard `Navigator` is acceptable).

## 3. Token-Efficient Workflow
1. Make targeted edits; never rewrite whole files unnecessarily.
2. Before coding a new feature, output a 3-5 bullet file plan and wait for confirmation unless told to proceed.
3. After any `.dart` edit, run `dart analyze` (or use Dart MCP) and fix all errors/warnings before finishing.
4. Code identifiers in clear English; UI labels, validation, and error messages in natural Vietnamese.
5. Keep `build()` methods under ~120 lines by extracting reusable widgets into `widgets/`.
