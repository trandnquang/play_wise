# PlayWise — Project Constitution

## 1. Identity & Target
- **Project**: `play_wise` (PlayWise) — PC game deal aggregator, store price comparator, and target-price tracker.
- **Target Runtime**: Flutter Web on **Google Chrome** (`flutter run -d chrome`) for HUSC Mobile Dev final defense (Flutter 3.24+ / Dart 3.4+).
- **Tech Stack**: Material 3 (custom Modern Dark Slate + Light toggle), `dio` (CheapShark API v1.0), `provider`, `supabase_flutter`, `shared_preferences`, `intl`, `url_launcher`, `google_fonts`, `lucide_icons_flutter`.

## 2. Core Engineering Philosophy (Anti-Bloat & Anti-Slop)
- **Human-first code**: Concise, readable, easy for a student to explain line-by-line orally.
- **Strictly Forbidden**:
  - NO Clean Architecture 5-layer boilerplate, BLoC, Riverpod, GetX, `get_it`, `shadcn_ui`, `forui`.
  - NO code generation (`freezed`, `json_serializable`, `build_runner`).
  - NO mobile-only APIs (`dart:io`, `sqflite`, `flutter_secure_storage`, camera/QR/GPS/FCM).
  - NO out-of-scope features (shopping cart, checkout, background push notifications, admin CMS, RAWG/secondary game API, social comments).
  - NO default Material 3 purple/pink "AI Slop" UI — strictly follow `playwise-design-system.md`.

## 3. Token-Efficient Workflow
1. Make targeted edits; never rewrite whole files unnecessarily.
2. Before coding a new screen or feature, state a brief 3–5 bullet file plan (or run `/playwise-brainstorm` if UX is undecided) and wait for confirmation unless told to proceed.
3. After any `.dart` edit, run `dart analyze` (or Dart MCP diagnostics) and fix all errors/warnings before finishing.
4. Code identifiers in clear English; UI labels, validation, and error messages in natural Vietnamese.
5. Keep `build()` methods under ~120 lines by extracting reusable widgets into `widgets/`.
