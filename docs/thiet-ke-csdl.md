# Thiết kế CSDL hệ thống quản lý lịch

Tài liệu này mô tả thiết kế cơ sở dữ liệu của hệ thống quản lý lịch dựa trên schema hiện có trong:

- `BE/database/migrations/*`
- `BE/app/Models/*`
- `BE/app/Support/DefaultScheduleSeeder.php`
- `FE/lib/data/datasources/db_helper.dart`

Phạm vi gồm 2 lớp dữ liệu:

- `Backend DB`: CSDL nghiệp vụ chính của Laravel API.
- `Frontend Local DB`: SQLite cục bộ trong Flutter để lưu và truy xuất dữ liệu lịch ở client.

## 1. Mục tiêu thiết kế

- Quản lý dữ liệu theo từng người dùng.
- Tổ chức lịch theo học kỳ.
- Phân loại lịch bằng danh mục màu sắc.
- Hỗ trợ 2 dạng lịch:
  - `fixed_schedules`: lịch cố định theo thứ trong tuần.
  - `schedule_events`: sự kiện phát sinh theo mốc thời gian cụ thể.
- Hỗ trợ nhắc nhở, lặp lại, ghi chú, metadata mở rộng.
- Tách riêng dữ liệu xác thực API token khỏi bảng người dùng.

## 2. Mô hình dữ liệu tổng thể

```mermaid
erDiagram
    USERS ||--o{ API_TOKENS : owns
    USERS ||--o{ SEMESTERS : owns
    USERS ||--o{ CATEGORIES : owns
    USERS ||--o{ FIXED_SCHEDULES : owns
    USERS ||--o{ SCHEDULE_EVENTS : owns

    SEMESTERS ||--o{ CATEGORIES : groups
    CATEGORIES ||--o{ FIXED_SCHEDULES : classifies
    CATEGORIES ||--o{ SCHEDULE_EVENTS : classifies

    USERS {
        bigint id PK
        varchar name
        varchar email UK
        timestamp email_verified_at
        varchar password
        varchar remember_token
        timestamp created_at
        timestamp updated_at
    }

    API_TOKENS {
        bigint id PK
        bigint user_id FK
        varchar name
        varchar token UK
        timestamp last_used_at
        timestamp created_at
        timestamp updated_at
    }

    SEMESTERS {
        bigint id PK
        bigint user_id FK
        varchar name
        datetime start_date
        datetime end_date
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    CATEGORIES {
        bigint id PK
        bigint user_id FK
        bigint semester_id FK
        varchar name
        varchar type
        varchar color
        text meta_data
        timestamp created_at
        timestamp updated_at
    }

    FIXED_SCHEDULES {
        bigint id PK
        bigint user_id FK
        bigint category_id FK
        tinyint day_of_week
        smallint start_time_minutes
        smallint end_time_minutes
        varchar location
        text description
        int remind_minutes_before
        varchar recurrence_rule
        text meta_data
        timestamp created_at
        timestamp updated_at
    }

    SCHEDULE_EVENTS {
        bigint id PK
        bigint user_id FK
        bigint category_id FK
        varchar title
        datetime start_epoch
        datetime end_epoch
        varchar event_type
        boolean is_done
        boolean is_override
        varchar location
        text description
        int remind_minutes_before
        varchar recurrence_rule
        text meta_data
        timestamp created_at
        timestamp updated_at
    }
```

## 3. Thiết kế CSDL backend

### 3.1. Bảng `users`

Chức năng: lưu thông tin tài khoản người dùng.

| Cột | Kiểu | Ràng buộc | Ý nghĩa |
|---|---|---|---|
| `id` | bigint | PK | Khóa chính |
| `name` | string | not null | Tên người dùng |
| `email` | string | unique, not null | Email đăng nhập |
| `email_verified_at` | timestamp | nullable | Thời điểm xác thực email |
| `password` | string | not null | Mật khẩu đã hash |
| `remember_token` | string | nullable | Token ghi nhớ phiên |
| `created_at` | timestamp |  | Thời gian tạo |
| `updated_at` | timestamp |  | Thời gian cập nhật |

Quan hệ:

- 1 user có nhiều `api_tokens`
- 1 user có nhiều `semesters`
- 1 user có nhiều `categories`
- 1 user có nhiều `fixed_schedules`
- 1 user có nhiều `schedule_events`

### 3.2. Bảng `api_tokens`

Chức năng: lưu token truy cập API theo thiết bị hoặc phiên đăng nhập.

| Cột | Kiểu | Ràng buộc | Ý nghĩa |
|---|---|---|---|
| `id` | bigint | PK | Khóa chính |
| `user_id` | bigint | FK -> `users.id`, cascade delete | Chủ sở hữu token |
| `name` | string | nullable | Tên thiết bị hoặc nguồn cấp token |
| `token` | string(64) | unique, not null | SHA-256 của plain token |
| `last_used_at` | timestamp | nullable | Lần dùng gần nhất |
| `created_at` | timestamp |  | Thời gian tạo |
| `updated_at` | timestamp |  | Thời gian cập nhật |

Ghi chú:

- API trả về `plainTextToken`, còn DB chỉ lưu bản hash.
- Khi user bị xóa, toàn bộ token bị xóa theo.

### 3.3. Bảng `semesters`

Chức năng: lưu học kỳ hoặc khoảng thời gian làm việc của người dùng.

| Cột | Kiểu | Ràng buộc | Ý nghĩa |
|---|---|---|---|
| `id` | bigint | PK | Khóa chính |
| `user_id` | bigint | FK -> `users.id`, cascade delete | Chủ sở hữu học kỳ |
| `name` | string | not null | Tên học kỳ |
| `start_date` | datetime | not null | Ngày bắt đầu |
| `end_date` | datetime | not null | Ngày kết thúc |
| `is_active` | boolean | default false | Học kỳ đang hoạt động |
| `created_at` | timestamp |  | Thời gian tạo |
| `updated_at` | timestamp |  | Thời gian cập nhật |

Quan hệ:

- 1 `semester` có nhiều `categories`

Ràng buộc nghiệp vụ:

- `end_date >= start_date`
- Mỗi user có thể có nhiều học kỳ.
- Tại tầng ứng dụng, khi kích hoạt một học kỳ mới thì các học kỳ khác của cùng user bị set `is_active = false`.

Lưu ý:

- Hiện tại chưa có unique index ở mức DB để ép mỗi user chỉ có 1 học kỳ active. Quy tắc này đang được đảm bảo ở tầng controller/service.

### 3.4. Bảng `categories`

Chức năng: danh mục phân loại lịch, gắn với học kỳ và màu hiển thị.

| Cột | Kiểu | Ràng buộc | Ý nghĩa |
|---|---|---|---|
| `id` | bigint | PK | Khóa chính |
| `user_id` | bigint | FK -> `users.id`, cascade delete | Chủ sở hữu danh mục |
| `semester_id` | bigint | FK -> `semesters.id`, cascade delete | Học kỳ chứa danh mục |
| `name` | string | not null | Tên danh mục |
| `type` | string | not null | Mã loại, ví dụ `study`, `work`, `other` |
| `color` | string | not null | Màu hiển thị |
| `meta_data` | text | nullable | JSON/string mở rộng |
| `created_at` | timestamp |  | Thời gian tạo |
| `updated_at` | timestamp |  | Thời gian cập nhật |

Quan hệ:

- 1 `category` thuộc 1 `semester`
- 1 `category` có nhiều `fixed_schedules`
- 1 `category` có nhiều `schedule_events`

Ràng buộc DB:

- unique `('semester_id', 'type')`

Ý nghĩa ràng buộc:

- Trong một học kỳ, mỗi `type` chỉ tồn tại 1 category.
- Seeder mặc định sinh 3 category đầu tiên:
  - `study`
  - `work`
  - `other`

Lưu ý:

- Controller hiện cho phép tạo `type` tùy ý, nhưng do unique theo `(semester_id, type)`, không thể tạo 2 category trùng `type` trong cùng học kỳ.

### 3.5. Bảng `fixed_schedules`

Chức năng: lưu lịch cố định lặp theo thứ trong tuần.

| Cột | Kiểu | Ràng buộc | Ý nghĩa |
|---|---|---|---|
| `id` | bigint | PK | Khóa chính |
| `user_id` | bigint | FK -> `users.id`, cascade delete | Chủ sở hữu lịch |
| `category_id` | bigint | FK -> `categories.id`, cascade delete | Danh mục của lịch |
| `day_of_week` | unsigned tinyint | not null | Thứ trong tuần, từ `1..7` |
| `start_time_minutes` | unsigned smallint | not null | Số phút từ 00:00 bắt đầu |
| `end_time_minutes` | unsigned smallint | not null | Số phút từ 00:00 kết thúc |
| `location` | string | nullable | Địa điểm |
| `description` | text | nullable | Mô tả |
| `remind_minutes_before` | unsigned int | default 0 | Số phút nhắc trước |
| `recurrence_rule` | string | nullable | Quy tắc lặp |
| `meta_data` | text | nullable | JSON/string mở rộng |
| `created_at` | timestamp |  | Thời gian tạo |
| `updated_at` | timestamp |  | Thời gian cập nhật |

Index:

- index `('user_id', 'day_of_week')`

Ràng buộc nghiệp vụ:

- `day_of_week` nằm trong `1..7`
- `start_time_minutes` nằm trong `0..1439`
- `end_time_minutes` nằm trong `1..1440`
- `end_time_minutes > start_time_minutes`

Ý nghĩa:

- Phù hợp cho lịch học/làm việc lặp hàng tuần.
- Khi render timeline, FE có thể lấy lịch theo ngày hoặc theo học kỳ rồi expand sang từng ngày thực tế.

### 3.6. Bảng `schedule_events`

Chức năng: lưu sự kiện cụ thể theo mốc thời gian.

| Cột | Kiểu | Ràng buộc | Ý nghĩa |
|---|---|---|---|
| `id` | bigint | PK | Khóa chính |
| `user_id` | bigint | FK -> `users.id`, cascade delete | Chủ sở hữu sự kiện |
| `category_id` | bigint | FK -> `categories.id`, cascade delete | Danh mục sự kiện |
| `title` | string | not null | Tiêu đề sự kiện |
| `start_epoch` | datetime | not null | Thời điểm bắt đầu |
| `end_epoch` | datetime | not null | Thời điểm kết thúc |
| `event_type` | string | not null | Loại sự kiện |
| `is_done` | boolean | default false | Đã hoàn thành hay chưa |
| `is_override` | boolean | default false | Có phải bản ghi ghi đè lịch cố định hay không |
| `location` | string | nullable | Địa điểm |
| `description` | text | nullable | Mô tả |
| `remind_minutes_before` | unsigned int | default 0 | Số phút nhắc trước |
| `recurrence_rule` | string | nullable | Quy tắc lặp |
| `meta_data` | text | nullable | JSON/string mở rộng |
| `created_at` | timestamp |  | Thời gian tạo |
| `updated_at` | timestamp |  | Thời gian cập nhật |

Index:

- index `('user_id', 'start_epoch', 'end_epoch')`

Ràng buộc nghiệp vụ:

- `end_epoch > start_epoch`
- truy vấn danh sách theo khoảng thời gian dùng điều kiện giao nhau:
  - `start_epoch <= end`
  - `end_epoch >= start`

Ví dụ `event_type` từ FE comment:

- `exam`
- `deadline`
- `day_off`
- `make_up`
- `overtime`
- `other`

## 4. Luồng dữ liệu và quan hệ nghiệp vụ

### 4.1. Luồng khởi tạo user

Khi đăng ký hoặc đăng nhập:

1. tạo hoặc xác thực `users`
2. sinh `api_tokens`
3. nếu user chưa có học kỳ active thì seed:
   - 1 `semester` mặc định: `Kỳ Hiện tại`
   - 3 `categories` mặc định: `study`, `work`, `other`

### 4.2. Luồng tạo lịch

- `semester` là đơn vị phân vùng dữ liệu theo giai đoạn học tập/làm việc.
- `category` là lớp phân loại trực tiếp cho cả lịch cố định và sự kiện.
- `fixed_schedules` dùng cho mẫu lịch lặp theo tuần.
- `schedule_events` dùng cho lịch phát sinh, lịch bù, deadline, thi, nghỉ, ghi đè.

### 4.3. Xóa dây chuyền

Do các FK đều `cascadeOnDelete`, khi xóa:

- xóa `user` sẽ xóa toàn bộ dữ liệu con
- xóa `semester` sẽ xóa `categories` thuộc học kỳ đó
- xóa `category` sẽ xóa cả `fixed_schedules` và `schedule_events` liên quan

## 5. Thiết kế local SQLite phía Flutter

SQLite local phục vụ cache/lưu trữ cục bộ. Schema local không lưu bảng `users` hay `api_tokens`, chỉ tập trung dữ liệu lịch.

## 5.1. ERD local

```mermaid
erDiagram
    SEMESTERS ||--o{ CATEGORIES : groups
    CATEGORIES ||--o{ FIXED_SCHEDULES : classifies
    CATEGORIES ||--o{ EVENTS : classifies
```

## 5.2. Bảng `semesters`

| Cột | Kiểu SQLite | Ràng buộc |
|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT |
| `name` | TEXT | NOT NULL |
| `start_date` | TEXT | NOT NULL |
| `end_date` | TEXT | NOT NULL |
| `is_active` | INTEGER | NOT NULL DEFAULT 0 |

Đặc điểm:

- `start_date`, `end_date` lưu chuỗi ISO-8601.
- không có `user_id`.

## 5.3. Bảng `categories`

| Cột | Kiểu SQLite | Ràng buộc |
|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT |
| `semester_id` | INTEGER | NOT NULL, FK |
| `name` | TEXT | NOT NULL |
| `type` | TEXT | NOT NULL |
| `color` | TEXT | NOT NULL |
| `meta_data` | TEXT | NULL |

Đặc điểm:

- FK `semester_id -> semesters(id) ON DELETE CASCADE`
- local DB hiện chưa tạo unique index `(semester_id, type)` như backend

## 5.4. Bảng `fixed_schedules`

| Cột | Kiểu SQLite | Ràng buộc |
|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT |
| `category_id` | INTEGER | NOT NULL, FK |
| `day_of_week` | INTEGER | NOT NULL |
| `start_time_minutes` | INTEGER | NOT NULL |
| `end_time_minutes` | INTEGER | NOT NULL |
| `location` | TEXT | NULL |
| `description` | TEXT | NULL |
| `remind_minutes_before` | INTEGER | DEFAULT 0 |
| `recurrence_rule` | TEXT | NULL |
| `meta_data` | TEXT | NULL |

Đặc điểm:

- FK `category_id -> categories(id) ON DELETE CASCADE`
- không có `user_id`

## 5.5. Bảng `events`

| Cột | Kiểu SQLite | Ràng buộc |
|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT |
| `category_id` | INTEGER | NOT NULL, FK |
| `title` | TEXT | NOT NULL |
| `start_epoch` | INTEGER | NOT NULL |
| `end_epoch` | INTEGER | NOT NULL |
| `event_type` | TEXT | NOT NULL |
| `is_done` | INTEGER | NOT NULL DEFAULT 0 |
| `is_override` | INTEGER | NOT NULL DEFAULT 0 |
| `location` | TEXT | NULL |
| `description` | TEXT | NULL |
| `remind_minutes_before` | INTEGER | DEFAULT 0 |
| `recurrence_rule` | TEXT | NULL |
| `meta_data` | TEXT | NULL |

Index local:

- `idx_events_date(start_epoch, end_epoch)`
- `idx_events_category(category_id)`

Lưu ý:

- Backend dùng tên bảng `schedule_events`, local dùng `events`.
- Backend lưu `start_epoch`/`end_epoch` dạng `datetime`; local lưu dạng `INTEGER`.

## 6. Mapping backend và local DB

| Khía cạnh | Backend | Local SQLite |
|---|---|---|
| Quản lý người dùng | Có `users`, `api_tokens` | Không có |
| Tên bảng sự kiện | `schedule_events` | `events` |
| Chủ sở hữu dữ liệu | `user_id` ở nhiều bảng | Không có `user_id` |
| `semester.start/end` | `datetime` | `TEXT` ISO-8601 |
| `event.start/end` | `datetime` | `INTEGER` epoch |
| Unique category theo loại | Có `(semester_id, type)` | Chưa có |
| Cascade delete | Có | Có |

Ý nghĩa thiết kế:

- Backend là nguồn dữ liệu chuẩn.
- Local DB là lớp lưu trữ nhẹ, tối ưu cho app client.
- FE map dữ liệu API sang entity thống nhất và không yêu cầu local schema giống hoàn toàn backend.

## 7. Ràng buộc nghiệp vụ quan trọng

- Mỗi user có tập dữ liệu lịch riêng.
- Mỗi category phải thuộc đúng một semester.
- Mỗi fixed schedule và event phải thuộc đúng một category của chính user đó.
- Chỉ một học kỳ nên ở trạng thái active tại một thời điểm cho mỗi user.
- Trong cùng một học kỳ, mỗi `type` category chỉ có một bản ghi.
- Sự kiện và lịch cố định đều hỗ trợ:
  - `location`
  - `description`
  - `remind_minutes_before`
  - `recurrence_rule`
  - `meta_data`

## 8. Đề xuất hoàn thiện thêm

Các điểm dưới đây chưa bắt buộc để hệ thống chạy, nhưng nên cân nhắc nếu muốn chuẩn hóa thiết kế hơn:

- thêm unique partial rule hoặc cơ chế DB-level để đảm bảo mỗi user chỉ có 1 `semester.is_active = true`
- bổ sung index cho:
  - `categories(user_id, semester_id)`
  - `fixed_schedules(category_id)`
  - `schedule_events(category_id)`
- cân nhắc chuẩn hóa `event_type`, `type`, `recurrence_rule` bằng enum hoặc bảng danh mục nếu nghiệp vụ mở rộng
- cân nhắc lưu `meta_data` dưới dạng JSON native nếu DB engine hỗ trợ
- nếu local DB tiếp tục dùng offline-first, nên đồng bộ thêm unique `(semester_id, type)` để tránh sai khác với backend

## 9. Nguồn đối chiếu

- `BE/database/migrations/0001_01_01_000000_create_users_table.php`
- `BE/database/migrations/2026_04_08_000003_create_api_tokens_table.php`
- `BE/database/migrations/2026_04_08_000004_create_semesters_table.php`
- `BE/database/migrations/2026_04_08_000005_create_categories_table.php`
- `BE/database/migrations/2026_04_08_000006_create_fixed_schedules_table.php`
- `BE/database/migrations/2026_04_08_000007_create_schedule_events_table.php`
- `BE/app/Models/User.php`
- `BE/app/Models/ApiToken.php`
- `BE/app/Models/Semester.php`
- `BE/app/Models/Category.php`
- `BE/app/Models/FixedSchedule.php`
- `BE/app/Models/ScheduleEvent.php`
- `BE/app/Support/DefaultScheduleSeeder.php`
- `FE/lib/data/datasources/db_helper.dart`
