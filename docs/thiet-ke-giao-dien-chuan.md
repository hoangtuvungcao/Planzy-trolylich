# Thiết Kế Giao Diện Chuẩn

## 1. Mục tiêu thiết kế

Giao diện của hệ thống quản lý lịch cần đạt các mục tiêu sau:

- dễ học, dễ dùng với sinh viên và người đi làm
- xem lịch nhanh, không bị rối thông tin
- thao tác thêm lịch trong ít bước
- đồng nhất giữa các màn hình
- hiển thị tốt trên điện thoại và web

Hướng thiết kế phù hợp với sản phẩm hiện tại:

- ưu tiên đọc nhanh
- ưu tiên thao tác ngay
- bố cục rõ, ít nhiễu
- màu sắc dùng để phân loại lịch thay vì trang trí quá mức

## 2. Nguyên tắc giao diện chuẩn

### 2.1. Tính nhất quán

- cùng một hành động phải dùng cùng vị trí và cùng cách đặt tên
- nút chính luôn là màu nổi bật nhất
- các form nhập liệu dùng cùng kiểu label, placeholder, validate

### 2.2. Tối giản thao tác

- người dùng phải thêm được lịch trong 1 đến 2 bước
- màn hình chính hiển thị ngay dữ liệu quan trọng nhất
- hạn chế popup không cần thiết

### 2.3. Phân cấp thị giác rõ ràng

- tiêu đề lớn, đậm
- thông tin thời gian là lớp thông tin ưu tiên cao
- ghi chú và mô tả là lớp thông tin phụ

### 2.4. Dễ đọc và dễ chạm

- cỡ chữ thân bài từ `14px` đến `16px`
- nút bấm tối thiểu cao `44px`
- khoảng cách theo lưới `8px`

### 2.5. Phản hồi hệ thống rõ ràng

- hiển thị loading khi tải dữ liệu
- hiển thị thông báo thành công/thất bại sau khi lưu
- trường nhập sai phải có thông báo cụ thể

## 3. Phong cách giao diện đề xuất

### 3.1. Bảng màu

| Vai trò | Màu | Ý nghĩa |
|---|---|---|
| Primary | `#1D4ED8` | hành động chính, nút chính |
| Secondary | `#0F766E` | trạng thái ổn định, hỗ trợ |
| Accent | `#F59E0B` | nhấn mạnh deadline hoặc cảnh báo nhẹ |
| Background | `#F8FAFC` | nền tổng thể |
| Surface | `#FFFFFF` | thẻ, form, khối dữ liệu |
| Text Primary | `#0F172A` | nội dung chính |
| Text Secondary | `#475569` | nội dung phụ |
| Error | `#DC2626` | lỗi nhập liệu hoặc lỗi thao tác |

Màu danh mục lịch:

- Học tập: `#2563EB`
- Làm việc: `#EA580C`
- Khác: `#9333EA`

### 3.2. Typography

Font đề xuất:

- `Be Vietnam Pro` hoặc `SVN-Gilroy` nếu làm mockup
- nếu cần đơn giản, dùng `Inter`

Quy chuẩn chữ:

- Tiêu đề màn hình: `24px`, `bold`
- Tiêu đề khối: `18px`, `semibold`
- Nội dung chính: `14px` đến `16px`
- Caption: `12px`

### 3.3. Spacing và bo góc

- lưới khoảng cách: `4px`, `8px`, `12px`, `16px`, `24px`
- card và ô nhập liệu: bo góc `12px`
- sheet và dialog: bo góc `16px`

## 4. Kiến trúc điều hướng màn hình

```mermaid
flowchart LR
    login["Đăng nhập / Đăng ký"]
    home["Trang chủ - Timeline"]
    quickadd["Quick Add"]
    search["Tìm kiếm"]
    dashboard["Dashboard"]
    profile["Hồ sơ"]
    semester["Quản lý học kỳ"]
    category["Quản lý danh mục"]
    fixed["Lịch cố định"]
    event["Sự kiện"]

    login --> home
    home --> quickadd
    home --> search
    home --> dashboard
    home --> profile
    profile --> semester
    profile --> category
    quickadd --> fixed
    quickadd --> event
```

## 5. Danh sách màn hình chuẩn

### 5.1. Màn hình đăng nhập / đăng ký

Chức năng:

- nhập email, mật khẩu
- đăng nhập
- chuyển sang đăng ký tài khoản mới

Thành phần chính:

- logo hoặc tên ứng dụng
- ô email
- ô mật khẩu
- nút `Đăng nhập`
- liên kết `Tạo tài khoản`

Wireframe:

```text
+----------------------------------+
|            TRỢ LÝ LỊCH           |
|  Quản lý lịch học và công việc   |
|                                  |
|  Email                           |
|  [____________________________]  |
|                                  |
|  Mật khẩu                        |
|  [____________________________]  |
|                                  |
|  [       ĐĂNG NHẬP          ]    |
|                                  |
|  Chưa có tài khoản? Đăng ký      |
+----------------------------------+
```

### 5.2. Màn hình chính Timeline

Chức năng:

- xem lịch theo ngày, tuần, tháng
- xem nhanh sự kiện sắp tới
- điều hướng sang thêm lịch và tìm kiếm

Thành phần chính:

- app bar gồm tên ngày đang xem và nút tìm kiếm
- thanh chuyển chế độ `Ngày | Tuần | Tháng`
- danh sách timeline
- nút nổi `+` để thêm nhanh
- thanh điều hướng dưới

Wireframe:

```text
+----------------------------------+
| Hôm nay                [Tìm kiếm]|
|----------------------------------|
| [Ngày] [Tuần] [Tháng]            |
|                                  |
| 08:00  Học tập - Lập trình       |
|        Phòng A2 - Màu xanh       |
|                                  |
| 10:00  Họp nhóm đồ án            |
|        Online - Màu cam          |
|                                  |
| 14:00  Deadline nộp báo cáo      |
|        Màu vàng                  |
|                                  |
|                            [+]   |
|----------------------------------|
| Timeline | Dashboard | Hồ sơ     |
+----------------------------------+
```

### 5.3. Màn hình Quick Add

Chức năng:

- thêm nhanh lịch cố định hoặc sự kiện
- chọn loại lịch và nhập ít trường nhất có thể

Thành phần chính:

- chọn `Lịch cố định` hoặc `Sự kiện`
- tiêu đề
- danh mục
- thời gian
- địa điểm
- nút lưu

Wireframe:

```text
+----------------------------------+
| Thêm nhanh                        |
|----------------------------------|
| Loại: [Lịch cố định v]           |
| Tiêu đề                          |
| [____________________________]   |
| Danh mục                         |
| [Học tập                    v]   |
| Thứ / Ngày                       |
| [____________________________]   |
| Bắt đầu - Kết thúc               |
| [_____]  -  [_____]             |
| Địa điểm                         |
| [____________________________]   |
|                                  |
| [          LƯU LỊCH         ]    |
+----------------------------------+
```

### 5.4. Màn hình tìm kiếm và lọc

Chức năng:

- tìm theo tiêu đề
- lọc theo loại, danh mục, thời gian, trạng thái

Thành phần chính:

- thanh tìm kiếm
- filter chip
- danh sách kết quả

Wireframe:

```text
+----------------------------------+
| [Tìm lịch, sự kiện, deadline...] |
|----------------------------------|
| [Học tập] [Làm việc] [Tuần này]  |
|                                  |
| Kết quả 1                        |
| 09:00 - 11:00 | Học tập          |
|                                  |
| Kết quả 2                        |
| 14:00 - 15:00 | Sự kiện          |
|                                  |
| Kết quả 3                        |
| Deadline | Ngày mai              |
+----------------------------------+
```

### 5.5. Màn hình Dashboard

Chức năng:

- tổng hợp lịch hôm nay
- hiển thị deadline gần nhất
- hiển thị khoảng trống lịch
- hiển thị mức độ bận

Thành phần chính:

- thẻ `Hôm nay`
- thẻ `7 ngày tới`
- thẻ `Khe trống vàng`
- thẻ `Radar tải lịch`

Wireframe:

```text
+----------------------------------+
| Dashboard                        |
|----------------------------------|
| [Hôm nay]                        |
| 3 lịch | 1 deadline              |
|                                  |
| [7 ngày tới]                     |
| 8 công việc cần chú ý            |
|                                  |
| [Khe trống vàng]                 |
| 19:00 - 21:00 tối nay            |
|                                  |
| [Radar tải lịch]                 |
| Thứ 4 là ngày bận nhất           |
+----------------------------------+
```

### 5.6. Màn hình hồ sơ

Chức năng:

- xem thông tin người dùng
- đổi tên, email, mật khẩu
- vào quản lý học kỳ
- vào quản lý danh mục
- đăng xuất

Thành phần chính:

- avatar hoặc icon đại diện
- tên và email
- nhóm chức năng cài đặt
- nút `Đăng xuất`

## 6. Bộ thành phần giao diện chuẩn

Các component nên thống nhất toàn hệ thống:

- `AppBar`
- `BottomNavigationBar`
- `PrimaryButton`
- `SecondaryButton`
- `TextField`
- `Dropdown`
- `DatePicker`
- `TimePicker`
- `ScheduleCard`
- `CategoryChip`
- `EmptyState`
- `Toast / Snackbar`
- `BottomSheet`

Quy tắc dùng:

- `PrimaryButton` dùng cho hành động chính như lưu, đăng nhập
- `SecondaryButton` dùng cho hành động phụ như hủy, quay lại
- `ScheduleCard` phải luôn có: tiêu đề, thời gian, danh mục, màu nhận diện

## 7. Thiết kế responsive chuẩn

### 7.1. Mobile

- điều hướng chính đặt ở cuối màn hình
- ưu tiên thao tác một tay
- thông tin xếp dọc

### 7.2. Tablet

- có thể chia 2 cột
- cột trái là bộ lọc hoặc danh mục, cột phải là nội dung lịch

### 7.3. Web

- sidebar trái
- vùng nội dung chính ở giữa
- dashboard có thể hiển thị nhiều card cùng hàng

## 8. Chuẩn nhập liệu và thông báo lỗi

### 8.1. Chuẩn nhập liệu

- email phải đúng định dạng
- mật khẩu tối thiểu 6 ký tự
- thời gian kết thúc phải lớn hơn thời gian bắt đầu
- trường bắt buộc phải có dấu `*`

### 8.2. Thông báo lỗi mẫu

- `Email không đúng định dạng`
- `Mật khẩu không được để trống`
- `Thời gian kết thúc phải lớn hơn thời gian bắt đầu`
- `Lưu lịch thất bại, vui lòng thử lại`

### 8.3. Thông báo thành công mẫu

- `Đăng nhập thành công`
- `Đã lưu lịch`
- `Đã cập nhật học kỳ`
- `Đã xóa sự kiện`

## 9. Tiêu chí đánh giá giao diện chuẩn

Một giao diện được xem là đạt chuẩn khi:

- người dùng mới có thể hiểu chức năng chính trong dưới 1 phút
- thêm được một lịch mới trong dưới 30 giây
- không có màn hình nào dùng ngôn ngữ hoặc màu sắc thiếu nhất quán
- dữ liệu quan trọng nhất luôn nằm trong vùng nhìn đầu tiên
- có trạng thái đầy đủ cho `loading`, `empty`, `error`, `success`

## 10. Kết luận

Thiết kế giao diện chuẩn cho hệ thống này nên theo hướng:

- trực quan
- ít thao tác
- ưu tiên timeline và quick add
- dùng màu để phân loại lịch
- nhất quán giữa mobile và web

Nếu đưa vào báo cáo, bộ giao diện trên là đủ chuẩn để trình bày phần thiết kế UI ở mức học phần nhập môn và bám sát hệ thống đang xây dựng.
