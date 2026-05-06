# Trợ Lý Lịch - Frontend (Flutter)

Đây là mã nguồn Frontend (ứng dụng Flutter) của hệ thống **Trợ Lý Lịch** (Quản lý lịch học và công việc cá nhân).

## Tính năng nổi bật

### 1. Quản lý Lịch & Sự kiện
- Hỗ trợ tạo Lịch cố định (Fixed Schedule) lặp lại hàng tuần.
- Hỗ trợ tạo Sự kiện phát sinh (Event) một lần.
- Tính năng **Thêm Lịch Nhanh (Quick Add)** với các Preset được cấu hình tối ưu sẵn cho sinh viên/học sinh Việt Nam (Các ca học, ca làm mặc định), tiết kiệm thao tác người dùng.

### 2. Theo dõi Thu nhập & Lương (Nâng cao)
- Cho phép nhập Lương/Thu nhập trên mỗi giờ làm khi tạo Lịch làm việc. Lương được tự động lưu vào trường `metaData` chuẩn JSON.
- **Thống kê Thu nhập thông minh:** 
  - Tính toán số tiền **Đã nhận** (Từ các ca làm đã đánh dấu hoàn thành).
  - Tính toán số tiền **Sắp tới/Chưa nhận** (Từ các ca làm chưa tới trong khoảng thời gian đang xét).

### 3. Đánh dấu Hoàn thành & Optimistic UI
- Cho phép người dùng tick chọn "Đã xong" ngay trên Timeline hoặc Trang Thống Kê.
- **Optimistic UI:** Khi bấm "Xong", giao diện lập tức chuyển trạng thái mượt mà (0ms trễ) nhờ việc tạo một Fake Event chèn thẳng vào BLoC State, trong khi API âm thầm gọi đồng bộ dưới nền.
- **Cơ chế Override (Ghi đè):** Sử dụng `targetFixedScheduleId` nhúng trong `metaData` của Sự kiện để ghi đè lên *một phiên bản cụ thể* của Lịch cứng lặp lại, cho phép đánh dấu Xong/Chưa xong từng buổi học/ca làm mà không ảnh hưởng tới các ngày khác.

### 4. Báo cáo & Thống kê Đa chiều (Dashboard)
- Trang Thống Kê (Completion Stats) bao gồm các bộ lọc thời gian thực (Time Filters):
  - Hôm nay
  - Tuần này
  - Tháng này
  - Toàn bộ Kỳ học
- Toàn bộ Tỷ lệ hoàn thành, Thu nhập, Danh sách việc cần làm sẽ tự động phản hồi ngay lập tức theo bộ lọc thời gian.

## Cấu trúc thư mục (Clean Architecture)
- `lib/core`: Chứa các Utilities, Services, Constants, Syncing, Notifications.
- `lib/data`: Data Sources (API, Local DB), Repositories Implementation.
- `lib/domain`: Entities, Logic Engines (ScheduleMergeEngine, FixedMappingEngine), Use Cases.
- `lib/presentation`: BLoC (State Management), Pages (UI), Widgets (Components).

## Yêu cầu môi trường
- Flutter SDK >= 3.x
- Dart >= 3.x
