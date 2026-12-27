# PlayWise — Bộ tài liệu Bảo vệ Đồ án (HUSC Mobile Dev)

> **Dự án**: `play_wise` (PlayWise) — Ứng dụng tổng hợp ưu đãi, so sánh giá đa cửa hàng và theo dõi mức giá mục tiêu cho game PC.
> **Môi trường demo**: Flutter Web trên **Google Chrome** (`16:9` Responsive) kết hợp dữ liệu thật từ **CheapShark Public API v1.0** và **Supabase Cloud (PostgreSQL + Auth + RLS)**.

---

## 0. Lệnh khởi chạy demo trên Google Chrome

> Trước khi chạy lần đầu, hãy đảm bảo đã chạy script [schema.sql](../supabase/schema.sql) trong **Supabase Dashboard → SQL Editor**.

```powershell
flutter run -d chrome `
  --dart-define=SUPABASE_URL=https://inffghgomgidgcvecyfl.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_I2ZsqjVC-wvqVeDCYyaOvg_9W5TcY5q
```

---

## 1. Kịch bản Demo trực tiếp trên Chrome (3–5 phút)

### Mở đầu (15 giây)
> *"Em chào thầy ạ. Hôm nay em xin trình bày ứng dụng **PlayWise** — nền tảng tổng hợp và so sánh giá game PC từ nhiều cửa hàng bản quyền như Steam, Epic Games Store, GOG, Humble Store (tương tự mô hình Websosanh/Skyscanner). Ứng dụng dùng dữ liệu thời gian thực từ **CheapShark API**, lưu tài khoản & danh sách theo dõi trên **Supabase Cloud**, hỗ trợ cả giao diện Sáng cho máy chiếu lẫn nền tối Dark Slate."*

### Luồng 1 — Khám phá ưu đãi bằng Chế độ Khách (~60 giây)
1. **Splash Screen**: Mở app cho thấy hiệu ứng **Fade + Scale** (`SplashScreen` dùng `SingleTickerProviderStateMixin` + `AnimationController` + `dispose()`).
2. **Chế độ Khách**: Tại `LoginScreen`, bấm **"Tiếp tục với Chế độ Khách"** để vào thẳng Tab 1 (**Khám phá**) mà không cần tài khoản.
3. **Dữ liệu thật song song**: Giải thích `DealNotifier.initialize()` gọi song song `GET /stores`, `GET /deals` và lịch sử tìm kiếm cục bộ bằng `Future.wait()`.
4. **Tương tác bộ lọc & Responsive**:
   - Tìm kiếm 1 game (ví dụ: `Witcher` hoặc `Hades`) → chỉ ra chip **Tìm gần đây** lưu bằng `shared_preferences`.
   - Thử lọc theo **Cửa hàng** (Steam/GOG), **Mức giá** (`Dưới $10`), **Sắp xếp** (`Giảm sâu nhất`).
   - Bấm nút **USD / VND** trên AppBar để thấy toàn bộ giá chuyển tức thời giữa `$` và `~₫`.
   - Co giãn nhẹ cửa sổ Chrome để minh họa lưới `LayoutBuilder` tự đổi từ 4 cột → 3 cột → 2 cột.

### Luồng 2 — Chi tiết game & So sánh đa cửa hàng (~45 giây)
1. Bấm vào một thẻ game bất kỳ → chỉ ra hiệu ứng chuyển ảnh **Hero** mượt mà cùng ảnh bìa HD lấy từ `steamAppID` (`capsule_616x353` → fallback `header` → `thumb`).
2. Trình bày bố cục 2 cột trên màn hình rộng Chrome:
   - Cột trái: Thẻ **Giá thấp nhất lịch sử** (kèm ngày ghi nhận chuyển từ Unix timestamp) và nhãn **Đang chạm đáy!** nếu giá hiện tại bằng đáy lịch sử.
   - Cột phải: **Bảng so sánh giá các cửa hàng** đã sắp xếp từ rẻ nhất lên đầu (dòng đầu nổi bật màu xanh **"Giá tốt nhất"**).
3. Bấm **"Đến cửa hàng"** → mở link chính thức của CheapShark sang tab Chrome mới (`url_launcher` với `webOnlyWindowName: '_blank'`) mà không thoát khỏi ứng dụng demo.

### Luồng 3 — Xác thực Supabase & Theo dõi mức giá mục tiêu (~90 giây)
1. Thử bấm **"Theo dõi mức giá mục tiêu"** (hoặc mở Tab 2 **Theo dõi**) khi đang là Khách → ứng dụng nhắc đăng nhập.
2. Đăng nhập (hoặc đăng ký tài khoản mới) → chứng minh xác thực thật qua **Supabase Auth**.
3. Mở 1 game bất kỳ → bấm **"Theo dõi mức giá mục tiêu"** → bấm chip **"Bằng giá hiện tại"** (hoặc đặt giá mục tiêu cao hơn/bằng giá đang bán 1 chút) + ghi chú → bấm **Lưu theo dõi**.
4. Chuyển sang Tab 2 (**Theo dõi**):
   - Chỉ ra **Badge xanh** đếm số game đã chạm giá mục tiêu trên thanh điều hướng `NavigationBar`.
   - Chỉ ra thẻ game có nhãn xanh **"Đã chạm giá mục tiêu!"** được tự động đẩy lên đầu danh sách.
   - Giải thích: `WishlistNotifier.loadWishlist()` tải danh sách từ bảng `wishlist_items` trên Supabase rồi gửi **đúng 1 request duy nhất** `GET /games?ids=...` lên CheapShark để đối chiếu giá mới nhất (tránh lỗi HTTP 429).
   - Thử **Sửa mức giá mục tiêu** (hạ thấp xuống → nhãn chạm mục tiêu tự tắt) và thử **Xóa** 1 mục → mở tab **Supabase Table Editor** xác nhận dữ liệu cập nhật thật theo thời gian thực.
5. Chuyển sang Tab 3 (**Tài khoản**):
   - Chỉ ra thẻ thống kê (**Game đang theo dõi**, **Đã chạm giá mục tiêu**).
   - Thử **Đổi tên hiển thị**, chuyển **USD/VND**, và bật/tắt **Giao diện nền tối (Dark Slate)**.

### Luồng 4 — Chứng minh 4 trạng thái bất đồng bộ (~30 giây)
1. **Trạng thái Rỗng**: Ở Tab **Khám phá**, nhập chuỗi vô nghĩa (ví dụ `zzzzxyz999`) → hiện `EmptyStateView` tiếng Việt kèm nút **Đặt lại bộ lọc**.
2. **Trạng thái Lỗi + Thử lại**: Mở Chrome DevTools (`F12`) → tab **Network** → chọn **Offline** → bấm nút làm mới (`Refresh`) → hiện `ErrorRetryView` thông báo lỗi tiếng Việt thân thiện + nút **Thử lại**. Bật lại **No throttling** rồi bấm **Thử lại** → dữ liệu tải lại bình thường.

---

## 2. Sơ đồ Kiến trúc 3 lớp thực tế

### Luồng dữ liệu một chiều (Unidirectional Data Flow)

```mermaid
flowchart LR
    UI["DiscoverScreen (UI Layer)\ncontext.watch / context.read"] -->|Gọi hành động| Provider["DealNotifier (State Layer)\nChangeNotifier + notifyListeners()"]
    Provider -->|Future.wait()| Service["CheapSharkService (Data Layer)\n1 instance Dio duy nhất"]
    Service -->|GET /stores & GET /deals| API["CheapShark API v1.0"]
    API -->|JSON thô| Service
    Service -->|fromJson() -> Typed Models| Provider
    Provider -->|notifyListeners()| UI
```

### Bảng phân bổ State Management (`Provider` vs `setState`)

| Thành phần | Công cụ State | Lý do kỹ thuật |
| :--- | :--- | :--- |
| `AuthNotifier` | `Provider` (`ChangeNotifier`) | Dùng chung toàn app: hồ sơ người dùng, Chế độ Khách, đơn vị `USD`/`VND`, `ThemeMode` Sáng/Tối. |
| `DealNotifier` | `Provider` (`ChangeNotifier`) | Giữ bộ nhớ đệm `Map<String, StoreInfo>` (tra tên cửa hàng dùng ở cả Tab 1, Chi tiết & Tab 2) và trạng thái bộ lọc Tab 1. |
| `WishlistNotifier` | `Provider` (`ChangeNotifier`) | Đồng bộ danh sách theo dõi giữa nút tim ở `GameDetailScreen`, danh sách Tab 2, Badge trên `AppShell` và số liệu thống kê ở `ProfileScreen`. |
| `SplashScreen` | `StatefulWidget` + `setState` | Chỉ quản lý `AnimationController` cục bộ trong vài giây khởi động, không chia sẻ ra ngoài. |
| `GameDetailScreen` | `StatefulWidget` + `setState` | Dữ liệu chi tiết thuộc riêng 1 `gameId` của màn hình đang mở, tự hủy khi pop màn hình. |
| `LoginScreen`, `RegisterScreen`, `TargetPriceDialog` | `StatefulWidget` + `setState` | Quản lý `TextEditingController`, trạng thái ẩn/hiện mật khẩu và validate form cục bộ. |

---

## 3. Bộ 10 câu hỏi vấn đáp sát bài giảng thầy Nguyễn Dũng

### Câu 1: Tại sao em chọn mô hình so sánh giá game thay vì làm ứng dụng giỏ hàng/thanh toán như thương mại điện tử thông thường?
- **Trả lời**: Game PC bản quyền được phân phối qua các nền tảng chính thức (Steam, Epic, GOG, Humble Store), nên bài toán thực tế nhất của người mua là **so sánh giá giữa các cửa hàng, xem giá thấp nhất lịch sử và theo dõi mức giá mục tiêu**. Mô hình này cho phép tập trung 100% vào dữ liệu thời gian thực (CheapShark API + Supabase Cloud) mà không phải tạo dữ liệu giả lập (mock) cho giỏ hàng hay thanh toán.

### Câu 2: Dự án tách 3 lớp như thế nào? Làm sao chứng minh tầng Giao diện (`screens/`) không phụ thuộc vào `Dio` hay `Supabase`?
- **Trả lời**:
  - **Tầng Dữ liệu (Model + Service)**: `lib/features/*/models/*.dart` và `lib/core/services/` (`cheapshark_service.dart`, `supabase_service.dart`, `local_prefs_service.dart`). Toàn bộ gọi HTTP (`Dio`), truy vấn `Supabase.instance.client` và parse `fromJson` đều nằm ở đây.
  - **Tầng Trạng thái (Provider)**: `auth_notifier.dart`, `deal_notifier.dart`, `wishlist_notifier.dart` gọi Service và phát tín hiệu bằng `notifyListeners()`, tuyệt đối không chứa `BuildContext` hay `Navigator`.
  - **Tầng Giao diện (UI)**: `screens/` và `widgets/` chỉ đọc state qua `context.watch<T>()` và gửi sự kiện qua `context.read<T>()`. Kiểm tra toàn bộ `lib/features/*/screens/` và `widgets/` có **0 import** `dio`, **0 import** `supabase_flutter` và **0 lần** parse `json[...]`.

### Câu 3: Vì sao danh sách ưu đãi và danh sách theo dõi dùng `Provider`, còn màn hình Chi tiết game (`GameDetailScreen`) lại dùng `setState`?
- **Trả lời**: Theo đúng nguyên tắc quản lý trạng thái trong Flutter: chỉ dùng `Provider` cho **trạng thái chia sẻ giữa nhiều màn hình** (`AuthNotifier`, `DealNotifier`, `WishlistNotifier`). Riêng `GameDetailScreen` (`lib/features/deals/screens/game_detail_screen.dart`) chỉ hiển thị chi tiết của 1 `gameId` tại thời điểm người dùng mở, không màn hình nào khác cần đọc lại state đó nên dùng `StatefulWidget` + `setState` giúp mã nguồn gọn, dễ theo dõi vòng đời và tự giải phóng bộ nhớ khi quay lại.

### Câu 4: Vai trò của `const`, `final`, Null Safety (`?`, `?.`, `??`) và `if (!mounted) return;` trong code của em là gì?
- **Trả lời**:
  - `const` giúp Flutter tái sử dụng Widget bất biến khi `build()` chạy lại, giảm cấp phát bộ nhớ.
  - `final` đảm bảo các trường trong Model (`GameDeal`, `GameDetail`, `WishlistItem`, `UserProfile`) bất biến (immutable), tránh sửa nhầm dữ liệu ngoài ý muốn.
  - Null Safety (`?`, `?.`, `??`) kết hợp `double.tryParse(...) ?? 0.0` giúp tránh crash `Null Check Operator` (toàn bộ dự án không lạm dụng dấu `!`) — đặc biệt quan trọng vì API CheapShark trả về các trường số dưới dạng chuỗi (`"9.99"`).
  - `if (!mounted) return;` đặt ngay sau mọi lệnh `await` trong `State` (`SplashScreen`, `LoginScreen`, `RegisterScreen`, `GameDetailScreen`, `WishlistScreen`, `ProfileScreen`) để đảm bảo không gọi `setState()` hay `Navigator` nếu người dùng đã rời màn hình trước khi request xong.

### Câu 5: Tại sao em dùng `Future.wait()` ở `DealNotifier` và endpoint lô `GET /games?ids=...` ở `WishlistNotifier`?
- **Trả lời**:
  - Trong `DealNotifier.initialize()` (`lib/features/deals/providers/deal_notifier.dart`), `/stores`, `/deals` và lịch sử tìm kiếm độc lập nhau nên gọi song song bằng `Future.wait()` giúp giảm gần một nửa thời gian chờ lúc mở ứng dụng.
  - Trong `WishlistNotifier.loadWishlist()` (`lib/features/wishlist/providers/wishlist_notifier.dart`), nếu lặp `for` gọi từng game một sẽ dễ bị CheapShark chặn lỗi **HTTP 429 (Too Many Requests)**. Thay vào đó, `CheapSharkService.getBatchPrices()` gom toàn bộ `gameId` vào **đúng 1 request** `GET /games?ids=id1,id2,...` để đối chiếu giá nhanh và an toàn.

### Câu 6: Vì sao dự án không dùng `sqflite` mà dùng `shared_preferences` kết hợp Supabase?
- **Trả lời**: Ứng dụng mục tiêu chạy trên **Flutter Web (Google Chrome)** mà `sqflite` chỉ hỗ trợ SQLite native trên Android/iOS (không chạy được trên Web). Vì vậy:
  - Dữ liệu cài đặt nhẹ trên trình duyệt (đơn vị `USD`/`VND`, chế độ Sáng/Tối, lịch sử tìm kiếm gần đây) được lưu bằng `shared_preferences` (`LocalPrefsService`).
  - Dữ liệu người dùng cần đồng bộ đa thiết bị (`profiles`, `wishlist_items`) được lưu trên **Supabase PostgreSQL** qua `SupabaseService`.

### Câu 7: Em xử lý ảnh bìa HD, vấn đề CORS trên Chrome và bố cục 16:9 như thế nào?
- **Trả lời**:
  - CheapShark trả về ảnh `thumb` khá nhỏ; trong `GameThumbnail` (`lib/core/widgets/game_thumbnail.dart`), khi có `steamAppID`, widget tự ưu tiên ảnh HD của Steam theo chuỗi fallback: `capsule_616x353.jpg` → `header.jpg` → CheapShark `thumb` → biểu tượng mặc định.
  - Mọi `Image.network` đều bọc trong `AspectRatio(16 / 9)` (`BoxFit.cover`), có đủ `loadingBuilder` và `errorBuilder` nên dù ảnh bị chặn CORS hay hỏng link cũng không bao giờ văng màn hình đỏ.
  - Trên Chrome 16:9, các màn hình được giới hạn chiều rộng tối đa (`ConstrainedBox` `maxWidth: 1200 / 960 / 720 / 480`) và `DiscoverScreen` dùng `LayoutBuilder` chia lưới 1–4 cột linh hoạt.

### Câu 8: Vai trò của `SingleTickerProviderStateMixin` và `dispose()` trong `SplashScreen`?
- **Trả lời**: Trong `lib/features/auth/screens/splash_screen.dart`, `SingleTickerProviderStateMixin` cung cấp `vsync: this` cho `AnimationController`, giúp khung hình animation đồng bộ với tần số quét của màn hình và tự tạm dừng khi tab không hiển thị. Việc gọi `_controller.dispose()` trong `dispose()` giải phóng Ticker để tránh rò rỉ bộ nhớ (memory leak). Tương tự, toàn bộ `TextEditingController` ở các form (`LoginScreen`, `RegisterScreen`, `DiscoverScreen`, `TargetPriceDialog`, `ProfileScreen`) đều được `.dispose()` đầy đủ.

### Câu 9: Bảo mật dữ liệu người dùng trên Supabase được xử lý như thế nào?
- **Trả lời**:
  - **Không hardcode bí mật vào Git**: `SupabaseConfig` (`lib/core/config/supabase_config.dart`) đọc `SUPABASE_URL` và `SUPABASE_PUBLISHABLE_KEY` qua `--dart-define` lúc biên dịch.
  - **Row Level Security (RLS)**: Cả hai bảng `profiles` và `wishlist_items` trong [schema.sql](../supabase/schema.sql) đều bật RLS chặt chẽ ở tầng database (`auth.uid() = id` và `auth.uid() = user_id`), đảm bảo người dùng chỉ có thể đọc/ghi/sửa/xóa đúng dữ liệu của chính mình, kể cả khi ai đó gọi trực tiếp REST API.

### Câu 10: Dự án đã viết Unit Test những phần nào và kết quả kiểm tra tĩnh `dart analyze` ra sao?
- **Trả lời**: Dự án đã có **16 bài test tự động** trong thư mục `test/` và đều vượt qua 100%, đồng thời `dart analyze` đạt **0 lỗi, 0 cảnh báo**:
  - `test/game_deal_test.dart`: kiểm thử `StoreInfo.fromJson`, `GameDeal.fromJson` (parse chuỗi số và dữ liệu lỗi), `PriceFormatter` (`USD`, `VND`, `-X%`) và chuỗi fallback ảnh Steam HD của `GameThumbnail`.
  - `test/game_detail_test.dart`: kiểm thử `GameDetail.fromJson`, chuyển đổi ngày Unix timestamp, tự sắp xếp giá cửa hàng tăng dần và nhận diện `isAtHistoricalLow`.
  - `test/wishlist_item_test.dart`: kiểm thử `WishlistItem.fromJson`, `toUpsertJson`, logic `isTargetReached`, tính chênh lệch giá `priceSavedSinceAdded` và sắp xếp `sortByTargetReached`.
  - `test/user_profile_test.dart`: kiểm thử `UserProfile.fromJson` và `toJson`.
  - `test/widget_test.dart`: kiểm thử luồng `SplashScreen` → `LoginScreen` → Chế độ Khách → `AppShell` (3 tab) và thông báo validate tiếng Việt.
