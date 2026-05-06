# Thiết Kế Giao Diện Theo Dự Án Hiện Tại

Tài liệu này mô tả giao diện **đúng theo code Flutter đang có** trong thư mục `FE/lib`, không phải bản đề xuất chuẩn hóa.

## 1. Kết luận nhanh

Giao diện trong dự án hiện tại có các đặc điểm sau:

- không dùng `BottomNavigationBar`
- màn hình chính dùng `AppBar` có tab ở phía trên
- có 2 tab chính: `Lịch của bạn` và `Tổng quan lịch`
- `Quick Add` là một `BottomSheet`/`fullscreen dialog`, không phải form rời đơn giản
- `Search` có khối `Gợi ý nổi bật`, chip nhanh và nhiều bộ lọc
- `Profile` hiện chỉ là màn cập nhật tài khoản, chưa có giao diện quản lý học kỳ hay danh mục riêng ở FE
- theme thực tế là tông `xanh rêu + cam đất + kem`, không phải xanh dương hiện đại

## 2. Đối chiếu các điểm lệch so với bản mô tả trước

### 2.1. Điều hướng chính

Mô tả trước nói có thanh điều hướng dưới `Timeline | Dashboard | Hồ sơ`.

Thực tế:

- không có `BottomNavigationBar`
- `Timeline` và `Dashboard` nằm trong `TabBarView` bên dưới `AppBar`
- `Hồ sơ`, `Tìm kiếm`, `Đăng xuất`, `Thông báo` là icon trên `AppBar`

Đối chiếu:

- [timeline_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/timeline_page.dart:112)
- [timeline_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/timeline_page.dart:184)
- [timeline_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/timeline_page.dart:217)

### 2.2. Màn hình Dashboard

Mô tả trước chỉ nói dashboard có vài card tổng hợp.

Thực tế dashboard giàu nội dung hơn:

- có hero card `Thao tác nhanh`
- có nút tắt tới `Deadline 7 ngày`, `Lịch thi`, `Thêm mục mới`
- có metric card `Hôm nay`, `7 ngày tới`, `Deadline`, `Hoàn thành`
- có phân tích `Khe trống vàng`, ngày bận nhất, ngày nhẹ nhất

Đối chiếu:

- [dashboard_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/dashboard_page.dart:117)
- [dashboard_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/dashboard_page.dart:153)
- [dashboard_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/dashboard_page.dart:214)

### 2.3. Màn hình Search

Mô tả trước chỉ gần đúng một phần.

Thực tế search gồm:

- ô tìm kiếm có nút xóa nhanh
- quick chip `Hôm nay`, `7 ngày tới`, `Deadline`, `Chưa xong`
- nút `Đặt lại`
- khối `Gợi ý nổi bật`
- gợi ý `Khe trống vàng`
- cụm filter ngang bằng dropdown
- kết quả hiển thị dưới dạng `Card + ListTile`

Đối chiếu:

- [search_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/search_page.dart:74)
- [search_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/search_page.dart:98)
- [search_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/search_page.dart:136)
- [search_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/search_page.dart:215)

### 2.4. Quick Add

Mô tả trước lệch khá nhiều ở phần này.

Thực tế `Quick Add` không phải chỉ là form nhập cơ bản, mà là một flow nhập nhanh có:

- `SegmentedButton`: `Học`, `Làm`, `Cá nhân`, `Sự kiện`
- khối `Gợi ý lúc này`
- khối `Preset thông minh`
- giá trị gần đây `recent values`
- chọn ngày hoặc chọn thứ
- chọn giờ bắt đầu/kết thúc
- reminder, recurrence
- trường động theo loại: `Giảng viên`, `Lương / thu nhập`, `Loại sự kiện`

Đối chiếu:

- [quick_add_bottom_sheet.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/quick_add/quick_add_bottom_sheet.dart:417)
- [quick_add_bottom_sheet.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/quick_add/quick_add_bottom_sheet.dart:438)
- [quick_add_bottom_sheet.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/quick_add/quick_add_bottom_sheet.dart:456)
- [quick_add_bottom_sheet.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/quick_add/quick_add_bottom_sheet.dart:507)
- [quick_add_bottom_sheet.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/quick_add/quick_add_bottom_sheet.dart:558)

### 2.5. Màn hình Profile

Mô tả trước gộp cả quản lý học kỳ và danh mục vào profile.

Thực tế FE hiện tại chỉ có:

- cập nhật `Họ tên`
- cập nhật `Email`
- đổi mật khẩu

Chưa thấy UI riêng cho:

- danh sách học kỳ
- kích hoạt học kỳ
- tạo danh mục
- đổi màu danh mục

Đối chiếu:

- [profile_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/profile_page.dart:75)
- [profile_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/profile_page.dart:133)
- [profile_page.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/pages/profile_page.dart:157)

### 2.6. Auth UI

Mô tả trước chỉ vẽ dạng login form cơ bản.

Thực tế auth dùng `AuthShell` với:

- nền gradient
- card giữa màn hình
- pill nhỏ phía trên `eyebrow`
- tiêu đề và mô tả canh giữa
- banner trạng thái lỗi/thông tin

Đối chiếu:

- [auth_shell.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/auth/auth_shell.dart:30)
- [auth_shell.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/auth/auth_shell.dart:67)
- [auth_shell.dart](/home/vantrong/Downloads/github/demo/FE/lib/presentation/widgets/auth/auth_shell.dart:106)

### 2.7. Màu sắc và visual language

Mô tả trước dùng bảng màu xanh dương phổ biến.

Thực tế theme hiện tại:

- `primary`: xanh rêu `#1E5A4F`
- `secondary/accent`: cam đất `#D58535`
- nền sáng: kem ngà `#F6F4EE`, `#FFFFFCF6`
- bo góc lớn: `24-32px`
- card ít đổ bóng, Material 3 mềm

Đối chiếu:

- [app_theme.dart](/home/vantrong/Downloads/github/demo/FE/lib/core/theme/app_theme.dart:4)
- [app_theme.dart](/home/vantrong/Downloads/github/demo/FE/lib/core/theme/app_theme.dart:19)
- [app_theme.dart](/home/vantrong/Downloads/github/demo/FE/lib/core/theme/app_theme.dart:70)
- [app_theme.dart](/home/vantrong/Downloads/github/demo/FE/lib/core/theme/app_theme.dart:86)

## 3. Cấu trúc giao diện đúng theo dự án

```mermaid
flowchart LR
    auth["AuthShell"]
    login["LoginPage"]
    register["RegisterPage"]
    timeline["TimelinePage"]
    scheduleTab["Tab: Lịch của bạn"]
    dashboardTab["Tab: Tổng quan lịch"]
    search["SearchPage"]
    quickAdd["QuickAddBottomSheet / QuickAddPage"]
    profile["ProfilePage"]

    auth --> login
    auth --> register
    login --> timeline
    register --> timeline
    timeline --> scheduleTab
    timeline --> dashboardTab
    timeline --> search
    timeline --> quickAdd
    timeline --> profile
```

## 4. Mô tả giao diện từng màn hình

### 4.1. `LoginPage` và `RegisterPage`

Bố cục chung:

- nền gradient sáng
- card cố định ở giữa màn hình
- phần đầu gồm `eyebrow`, `title`, `subtitle`
- phần thân là form
- dưới form có link chuyển trang

Phong cách:

- bo góc lớn khoảng `32px`
- bố cục tối giản, tập trung vào 1 card
- dùng icon trong ô nhập

### 4.2. `TimelinePage`

Đây là màn hình trung tâm và phức tạp nhất.

Phần trên:

- `AppBar` cao
- tiêu đề `Lịch của bạn`
- bản desktop có subtitle ngắn
- icon `Thông báo`, `Hồ sơ`, `Đăng xuất`, `Tìm kiếm`
- `TabBar` nằm trong `AppBar`

Phần nội dung tab `Lịch của bạn`:

- banner thông báo nếu app chưa có quyền notification
- card lớn bo tròn chứa toàn bộ nội dung lịch
- header có ngày đang chọn, kỳ học, số liệu nhanh
- card điều hướng ngày
- thanh chọn mode xem:
  - `Ngày`
  - `Danh sách`
  - `Tuần`
  - `Tháng`
- vùng timeline hiển thị theo mode

Phần nổi:

- `FloatingActionButton.extended` với nhãn `Thêm lịch`

### 4.3. `DashboardContent`

Dashboard được nhúng làm tab thứ hai trong `TimelinePage`.

Bố cục:

- hero card gradient đầu trang
- nhóm metric card
- các thẻ insight và phân tích
- các nút CTA mở search/quick add

Tính chất:

- mang tính dashboard phân tích, không chỉ là trang số liệu tĩnh
- nhấn vào CTA sẽ mở màn hình khác

### 4.4. `SearchPage`

Bố cục:

- `AppBar`
- ô tìm kiếm
- quick chip
- khối `Gợi ý nổi bật`
- hàng filter ngang cuộn được
- số lượng kết quả
- danh sách kết quả theo card

Điểm đặc trưng:

- có logic `Khe trống vàng`
- có lọc theo trạng thái hoàn thành
- có lọc theo loại sự kiện và khoảng thời gian

### 4.5. `QuickAddBottomSheet`

Đây là giao diện đặc trưng nhất của dự án.

Kiểu hiển thị:

- mở dưới dạng `DraggableScrollableSheet`
- hoặc mở full page qua `QuickAddPage`

Cấu trúc:

- tiêu đề `Thêm lịch siêu nhanh`
- mô tả ngắn về triết lý nhập nhanh
- `SegmentedButton` 4 loại
- khối gợi ý preset động
- preset thông minh dạng chip
- panel giá trị gần đây
- form động theo loại lịch

Tinh thần giao diện:

- ít chạm
- nhiều gợi ý
- tận dụng preset
- ưu tiên mobile first

### 4.6. `ProfilePage`

Bố cục:

- `AppBar`
- nền gradient dọc nhẹ
- card giữa màn hình
- pill `Tài khoản`
- form thông tin cá nhân
- form đổi mật khẩu

Lưu ý:

- đây không phải màn settings tổng hợp
- chưa phải hub quản lý học kỳ/danh mục ở frontend

## 5. Wireframe gần đúng với dự án hiện tại

### 5.1. Timeline

```text
+--------------------------------------------------+
| Lịch của bạn                      [chuông][hồ sơ]|
| Xem lịch theo ngày, tuần hoặc tháng [logout][?] |
| [ Lịch của bạn ] [ Tổng quan lịch ]             |
|--------------------------------------------------|
| [ 22/04/2026 ]  Kỳ học: Kỳ hiện tại             |
| [Trong ngày] [Hôm nay] [7 ngày tới]             |
| [ Tìm và lọc ] [ Hôm nay ]                      |
|--------------------------------------------------|
| [Ngày] [Danh sách] [Tuần] [Tháng]               |
|--------------------------------------------------|
|                 vùng timeline                    |
|                                                  |
|                                        [ + ]     |
+--------------------------------------------------+
```

### 5.2. Dashboard

```text
+--------------------------------------------------+
| Thao tác nhanh.                                  |
| Chọn một thao tác nhanh bên dưới để bắt đầu.     |
| [Deadline 7 ngày] [Lịch thi] [Thêm mục mới]      |
|--------------------------------------------------|
| [Hôm nay] [7 ngày tới] [Deadline] [Hoàn thành]   |
|--------------------------------------------------|
| Khe trống vàng / ngày bận nhất / ngày nhẹ nhất   |
| Danh sách gợi ý tiếp theo                        |
+--------------------------------------------------+
```

### 5.3. Search

```text
+--------------------------------------------------+
| Tìm kiếm & bộ lọc                                |
| [ Tiêu đề, địa điểm, mô tả...              x ]   |
| [Hôm nay] [7 ngày tới] [Deadline] [Chưa xong]    |
| [Đặt lại]                                        |
|--------------------------------------------------|
| Gợi ý nổi bật                                    |
| Khe trống vàng: ...                              |
| [Danh mục v] [Loại v] [Trạng thái v] [Phạm vi v] |
|--------------------------------------------------|
| 12 kết quả                              Đang lọc |
| [Card kết quả 1]                                 |
| [Card kết quả 2]                                 |
+--------------------------------------------------+
```

### 5.4. Quick Add

```text
+--------------------------------------------------+
| Thêm lịch siêu nhanh                         [x] |
| Không dùng AI. Ưu tiên preset...                |
| [Học] [Làm] [Cá nhân] [Sự kiện]                |
|--------------------------------------------------|
| Gợi ý lúc này: Ca học sáng                       |
| Lý do gợi ý...                         [Áp dụng] |
|--------------------------------------------------|
| Preset thông minh                                |
| [Ca sáng] [Ca chiều] [Tối] [Deadline] ...       |
|--------------------------------------------------|
| Tên lịch                                         |
| [............................................]   |
| Ngày áp dụng / Lặp vào thứ                       |
| Bắt đầu             Kết thúc                     |
| Địa điểm                                         |
| Nhắc trước                                       |
| Lặp lại                                          |
| [                Lưu lịch                    ]   |
+--------------------------------------------------+
```

## 6. Style guide đúng theo code hiện tại

### 6.1. Bảng màu

| Thành phần | Màu |
|---|---|
| Primary | `#1E5A4F` |
| Primary container | `#BFDCD2` |
| Accent/Secondary | `#D58535` |
| Canvas light | `#F6F4EE` |
| Surface light | `#FFFFFCF6` |
| Surface container low | `#F7F2E8` |
| Outline | `#95A29D` |

### 6.2. Hình khối

- card: bo góc `24px`
- auth shell: bo góc `32px`
- bottom sheet: bo góc top `28px`
- tab indicator: bo góc `16px`
- FAB: bo góc `20px`

### 6.3. Phong cách

- Material 3
- nền sáng kiểu kem
- card nổi nhẹ, không shadow nặng
- giao diện mềm, nhiều container bo tròn
- không theo phong cách “enterprise dashboard” cứng

## 7. Phạm vi UI hiện có và chưa có

### Đã có trong FE

- đăng nhập
- đăng ký
- timeline nhiều chế độ xem
- dashboard
- quick add
- search
- profile

### Chưa thấy UI riêng trong FE

- quản lý học kỳ bằng màn hình riêng
- quản lý danh mục bằng màn hình riêng
- màn đổi màu danh mục riêng
- settings tổng hợp

## 8. Kết luận

Nếu yêu cầu là mô tả giao diện **đúng y hệt dự án hiện tại**, thì phải bám theo tài liệu này thay vì bản `thiet-ke-giao-dien-chuan.md`.

Nói ngắn gọn:

- bản trước là bản chuẩn hóa để làm báo cáo
- bản này là bản đối chiếu đúng với code UI đang có
