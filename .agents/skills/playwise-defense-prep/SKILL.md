---
name: playwise-defense-prep
description: Generates a Vietnamese oral defense kit for PlayWise (3-5 min Chrome live demo script, real 3-layer architecture walkthrough, and 10 lecturer Q&A mapped to actual project files). Invoke manually with /playwise-defense-prep before presenting.
disable-model-invocation: true
---

# Prepare PlayWise Oral Defense Kit

Inspect `pubspec.yaml`, `lib/main.dart`, `lib/core/services/`, `lib/features/*/providers/`, and `test/` (read only key signatures/files to stay token-efficient) and output a Vietnamese presentation guide in `docs/defense-guide.md` (or chat if requested):

## 1. Kịch bản Demo trực tiếp trên Chrome (3–5 phút)
- **Mở đầu 15 giây**: Định vị rõ PlayWise là ứng dụng tổng hợp & so sánh giá game PC (giống Websosanh/Skyscanner), dùng dữ liệu thật từ CheapShark API + Supabase Cloud, thiết kế giao diện Material 3 tối giản (Dark Slate + Light mode cho máy chiếu).
- **Luồng 1 — Khám phá (Guest Mode)**: Mở Splash animation -> Tab Khám phá (gọi song song `/stores` & `/deals` bằng `Future.wait()`) -> Tìm kiếm, lọc theo cửa hàng (có logo thật) / giá, sắp xếp, đổi tiền tệ USD/VND và đổi giao diện Sáng/Tối.
- **Luồng 2 — Chi tiết & So sánh giá**: Bấm 1 game -> `Hero` animation với ảnh bìa HD từ `steamAppID` -> xem *Giá thấp nhất lịch sử* & bảng so sánh đa cửa hàng kèm logo store -> bấm *Đến cửa hàng* mở tab Chrome mới.
- **Luồng 3 — Xác thực & Theo dõi giá (Supabase CRUD)**: Đăng nhập -> lưu game + đặt giá mục tiêu -> mở Tab *Theo dõi* chứng minh batch `GET /games?ids=...` + nhãn *"Đã chạm giá mục tiêu!"* -> sửa mục tiêu giá & xóa -> kiểm chứng dữ liệu đổi thật trên Supabase Table Editor.
- **Luồng 4 — Chứng minh 4 trạng thái**: Bật Offline trong Chrome DevTools -> bấm làm mới để hiện thông báo lỗi tiếng Việt + nút *Thử lại*; tìm chuỗi vô nghĩa để hiện trạng thái Rỗng.

## 2. Sơ đồ kiến trúc 3 lớp thực tế
- Vẽ luồng đi từ `DiscoverScreen` (`context.watch`/`read`) -> `DealNotifier` (`notifyListeners`) -> `CheapSharkService` (`Dio` + `fromJson`) -> UI rebuild.
- Bảng giải thích rõ vì sao `AuthNotifier` / `DealNotifier` / `WishlistNotifier` dùng `Provider`, còn `GameDetailScreen` / `SplashScreen` / Form dùng `setState`.

## 3. 10 câu hỏi vấn đáp sát bài giảng thầy Nguyễn Dũng
Include concise, confident Vietnamese answers citing exact file names in the project:
1. Tại sao chọn mô hình so sánh giá thay vì làm giỏ hàng/thanh toán?
2. Cách tách 3 lớp trong dự án? Làm sao chứng minh `screens/` không phụ thuộc `Dio` hay `Supabase`?
3. Vì sao dùng `Provider` cho danh sách nhưng lại dùng `setState` ở màn hình Chi tiết?
4. Vai trò của `const`, `final`, Null Safety (`?`, `?.`, `??`) và `if (!mounted) return;`?
5. Tại sao dùng `Future.wait()` ở `DealNotifier` và batch `/games?ids=...` ở `WishlistNotifier`?
6. Vì sao không dùng `sqflite` mà dùng `shared_preferences` + Supabase?
7. Cách xử lý ảnh bìa HD (`steamAppID` fallback), CORS trên Chrome và bố cục 16:9?
8. Vai trò của `SingleTickerProviderStateMixin` và `dispose()` trong `SplashScreen`?
9. Bảo mật dữ liệu người dùng trên Supabase được xử lý thế nào (RLS)?
10. Dự án đã viết Unit Test những phần nào và chạy `dart analyze` ra sao?
