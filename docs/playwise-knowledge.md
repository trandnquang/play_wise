# PlayWise — Tài liệu Đặc tả & Tri thức Dự án (Reference On-Demand)

> **Lưu ý tiết kiệm Token**: File này đặt trong `docs/` (KHÔNG đặt trong `.agents/rules/`). Chỉ gắn thẻ `@docs/playwise-knowledge.md` khi cần tra cứu tổng thể phạm vi, kiến trúc hoặc lộ trình phát triển.

## 1. Tổng quan dự án
- **Tên ứng dụng**: PlayWise (`play_wise`)
- **Mục tiêu**: Đồ án cuối kỳ học phần Lập trình Ứng dụng cho Thiết bị Di động (HUSC), chạy demo trực tiếp trên trình duyệt **Chrome** (`flutter run -d chrome`).
- **Bài toán**: Tổng hợp deal giảm giá game PC từ nhiều cửa hàng bản quyền (Steam, GOG, Epic, Fanatical, Humble Store...), so sánh giá giữa các store kèm logo cửa hàng, hiển thị ảnh bìa HD từ `steamAppID`, xem giá thấp nhất lịch sử và cho phép người dùng lưu danh sách theo dõi kèm **Mức giá mục tiêu** trên Supabase.

## 2. Chốt Design System & Media
- **UI Kit**: Material 3 tùy biến sâu (Modern Dark Slate mặc định `#0B0F19` / `#131A2A`, viền mảnh `1px`, nút đổi Light Mode ở tab Tài khoản cho máy chiếu sáng) + `google_fonts` (`Plus Jakarta Sans` + `tabularFigures`) + `lucide_icons_flutter`.
- **Ảnh bìa HD**: Chuỗi fallback `capsule_616x353.jpg` -> `header.jpg` -> CheapShark `thumb` -> placeholder icon (kèm `WebHtmlElementStrategy.fallback` trên Flutter >= 3.29).
- **Logo cửa hàng**: Ghép `https://www.cheapshark.com` + `images.logo` / `images.icon` từ `GET /stores`.

## 3. Kiến trúc 3 lớp (Tối giản, không phình code)
- **Tầng UI (`screens/`, `widgets/`)**: Material 3, responsive Chrome 16:9, không `import dio`, không `import supabase_flutter`, không đọc `json['...']`.
- **Tầng State (`providers/` + `setState`)**:
  - `AuthNotifier` (Provider): phiên đăng nhập, `displayName`, đơn vị tiền tệ (`USD`/`VND`), chế độ Sáng/Tối.
  - `DealNotifier` (Provider): cache `stores` (kèm logo), danh sách `deals`, tìm kiếm, lọc store/giá, sắp xếp, lịch sử tìm kiếm gần nhất.
  - `WishlistNotifier` (Provider): đọc/ghi `wishlist_items` trên Supabase + đối chiếu giá batch 1 request qua `GET /games?ids=...`.
  - Cục bộ (`setState`): `SplashScreen`, `GameDetailScreen`, `LoginScreen`, `RegisterScreen`, `TargetPriceDialog`.
- **Tầng Data (`core/services/` + `models/`)**:
  - `CheapSharkService` (`Dio` — cấm set `User-Agent`), `SupabaseService` (`supabase_flutter`), `LocalPrefsService` (`shared_preferences`).
  - 4 Model thuần Dart viết tay `fromJson`/`toJson`: `StoreInfo`, `GameDeal`, `GameDetail` (+ `StoreOffer`), `WishlistItem`.

## 4. Lộ trình 6 phiên chat (Mỗi phiên = 1 New Chat để tối ưu Token)
1. **Phiên 1 — Khởi tạo nền tảng**: Chạy `/playwise-bootstrap` -> tạo `core/`, theme Modern Dark Slate + Light, `GameThumbnail`, `StoreLogoBadge`, `PriceFormatter`, `AppShell`, `main.dart`.
2. **Phiên 2 — Xác thực & Splash**: Chạy `/playwise-build-feature` cho `features/auth` (Splash animation + mixin + `dispose()`, Đăng nhập, Đăng ký, Chế độ Khách).
3. **Phiên 3 — Khám phá Deal (Tab 1)**: Chạy `/playwise-brainstorm` (nếu muốn duyệt trước bố cục lưới & thanh lọc) -> `/playwise-build-feature` cho `features/deals` (`CheapSharkService`, `Future.wait()` tải `/stores` + `/deals`, tìm kiếm + lịch sử, lọc, lưới responsive 4 trạng thái).
4. **Phiên 4 — Chi tiết & So sánh giá**: Chạy `/playwise-brainstorm` -> `/playwise-build-feature` cho `GameDetailScreen` (`setState`, `Hero` ảnh bìa HD, giá thấp nhất lịch sử, bảng so sánh store kèm logo, mở link bằng `url_launcher`).
5. **Phiên 5 — Theo dõi giá & Hồ sơ (Tab 2 & 3)**: Chạy `/playwise-supabase-sync` + `/playwise-build-feature` cho `WishlistScreen` (CRUD + batch `GET /games?ids=...` + nhãn đạt giá mục tiêu) và `ProfileScreen` (đổi tên, đổi USD/VND, đổi Sáng/Tối, thống kê).
6. **Phiên 6 — Kiểm thử & Bảo vệ**: Chạy Unit Test (`test/`), gọi `@defense-audit-rubric` rà soát rubric & anti-AI-slop, rồi chạy `/playwise-defense-prep` để sinh kịch bản demo Chrome và bộ 10 câu Q&A.
