# Bài Nộp Nhập Môn Thiết Kế Hệ Thống

## 1. Đề tài

**Xây dựng hệ thống quản lý lịch học và công việc cá nhân**

Hệ thống cho phép người dùng:

- đăng ký, đăng nhập tài khoản
- quản lý học kỳ
- quản lý danh mục lịch
- tạo lịch cố định theo tuần
- tạo sự kiện phát sinh theo thời gian cụ thể
- xem timeline lịch và nhận nhắc nhở

Phạm vi bài nộp này bám theo hệ thống thực tế trong repo `demo`, gồm ứng dụng Flutter phía người dùng và Laravel API phía máy chủ.

Lưu ý:

- phần nghiệp vụ bám theo hệ thống đang có
- phần CSDL dưới đây được trình bày theo hướng **chuẩn hóa để làm bài nộp**, nên sẽ loại bỏ một số thuộc tính dư thừa về mặt quan hệ dữ liệu

## 2. Tác nhân và yêu cầu chính

### 2.1. Tác nhân

- **Khách**: người chưa đăng nhập
- **Người dùng**: người đã xác thực
- **Dịch vụ nhắc nhở**: dịch vụ phụ trợ để gửi/thực hiện thông báo nhắc lịch

### 2.2. Chức năng chính

- Đăng ký tài khoản
- Đăng nhập, đăng xuất
- Xem và cập nhật hồ sơ
- Tạo và kích hoạt học kỳ
- Tạo danh mục lịch theo học kỳ
- Tạo, sửa, xóa lịch cố định
- Tạo, sửa, xóa sự kiện
- Xem lịch theo ngày, tuần, tháng
- Tìm kiếm, lọc lịch
- Đánh dấu hoàn thành lịch/sự kiện
- Thống kê tỷ lệ hoàn thành và dự tính/thống kê thu nhập (theo giờ làm)
- Đồng bộ nhắc nhở

## 3. Sơ đồ Use Case

```mermaid
flowchart LR
    guest["Khách"]
    user["Người dùng"]
    notify["Dịch vụ nhắc nhở"]

    subgraph system["Hệ thống quản lý lịch học và công việc cá nhân"]
        uc_register(("Đăng ký"))
        uc_login(("Đăng nhập"))
        uc_logout(("Đăng xuất"))
        uc_profile(("Xem/Cập nhật hồ sơ"))
        uc_semester(("Quản lý học kỳ"))
        uc_category(("Quản lý danh mục"))
        uc_fixed(("Quản lý lịch cố định"))
        uc_event(("Quản lý sự kiện"))
        uc_view(("Xem timeline lịch"))
        uc_search(("Tìm kiếm và lọc lịch"))
        uc_stats(("Thống kê hoàn thành & Thu nhập"))
        uc_reminder(("Thiết lập nhắc nhở"))
    end

    guest --> uc_register
    guest --> uc_login

    user --> uc_logout
    user --> uc_profile
    user --> uc_semester
    user --> uc_category
    user --> uc_fixed
    user --> uc_event
    user --> uc_view
    user --> uc_search
    user --> uc_stats
    user --> uc_reminder

    notify --> uc_reminder

    uc_fixed --> uc_view
    uc_event --> uc_view
    uc_semester --> uc_category
    uc_category --> uc_fixed
    uc_category --> uc_event
```

### 3.1. Mô tả ngắn các Use Case

| Use Case | Mô tả |
|---|---|
| Đăng ký | Tạo tài khoản mới cho người dùng |
| Đăng nhập | Xác thực người dùng và cấp token truy cập |
| Đăng xuất | Hủy token hiện tại |
| Xem/Cập nhật hồ sơ | Xem thông tin cá nhân, đổi tên, email, mật khẩu |
| Quản lý học kỳ | Tạo học kỳ mới, xem danh sách, kích hoạt học kỳ đang dùng |
| Quản lý danh mục | Tạo nhóm lịch như học tập, làm việc, cá nhân |
| Quản lý lịch cố định | Tạo lịch lặp theo thứ trong tuần |
| Quản lý sự kiện | Tạo lịch phát sinh như thi, deadline, họp |
| Xem timeline lịch | Xem lịch theo ngày, tuần, tháng và đánh dấu hoàn thành |
| Tìm kiếm và lọc lịch | Tìm theo tiêu đề, loại, khoảng thời gian |
| Thống kê hoàn thành & Thu nhập | Xem tỷ lệ hoàn thành, thống kê thu nhập theo ngày/tuần/tháng/kỳ |
| Thiết lập nhắc nhở | Đặt số phút nhắc trước cho lịch/sự kiện |

## 4. Sơ đồ Activity

Sơ đồ dưới đây mô tả luồng chính của người dùng từ đăng nhập đến quản lý lịch:

```mermaid
flowchart TD
    start([Bắt đầu])
    openApp[Mở ứng dụng]
    checkToken{Đã có phiên đăng nhập?}
    loginScreen[Hiển thị màn hình đăng nhập]
    inputAuth[Nhập email và mật khẩu]
    authApi[Gửi yêu cầu đăng nhập]
    authOk{Đăng nhập thành công?}
    home[Hiển thị màn hình chính]
    loadSemester[Tải học kỳ đang hoạt động]
    loadCategory[Tải danh mục]
    loadSchedule[Tải lịch cố định và sự kiện]
    viewTimeline[Xem timeline lịch]
    action{Người dùng muốn làm gì?}
    createSemester[Tạo hoặc kích hoạt học kỳ]
    createCategory[Tạo danh mục]
    createFixed[Tạo/Sửa/Xóa lịch cố định]
    createEvent[Tạo/Sửa/Xóa sự kiện]
    search[Thực hiện tìm kiếm/lọc]
    setReminder[Thiết lập nhắc nhở]
    saveData[Lưu dữ liệu]
    refresh[Tải lại timeline]
    logout[Đăng xuất]
    end([Kết thúc])

    start --> openApp --> checkToken
    checkToken -- Không --> loginScreen --> inputAuth --> authApi --> authOk
    authOk -- Không --> loginScreen
    checkToken -- Có --> home
    authOk -- Có --> home

    home --> loadSemester --> loadCategory --> loadSchedule --> viewTimeline --> action

    action -- Quản lý học kỳ --> createSemester --> saveData --> refresh --> viewTimeline
    action -- Quản lý danh mục --> createCategory --> saveData --> refresh --> viewTimeline
    action -- Quản lý lịch cố định --> createFixed --> saveData --> refresh --> viewTimeline
    action -- Quản lý sự kiện --> createEvent --> saveData --> refresh --> viewTimeline
    action -- Tìm kiếm/lọc --> search --> viewTimeline
    action -- Xem thống kê --> statsScreen[Màn hình Thống kê] --> action
    action -- Thiết lập nhắc nhở --> setReminder --> saveData --> refresh --> viewTimeline
    action -- Đăng xuất --> logout --> end
```

## 5. Thiết kế cơ sở dữ liệu chuẩn hóa

### 5.1. Mục tiêu thiết kế

Thiết kế CSDL cần đáp ứng:

- dữ liệu tách theo từng người dùng
- quản lý lịch theo từng học kỳ
- tránh dư thừa dữ liệu
- dễ mở rộng thêm loại lịch và tính năng nhắc nhở
- đảm bảo toàn vẹn tham chiếu giữa các bảng

### 5.2. Thực thể và quan hệ

Các thực thể chính:

- `users`
- `api_tokens`
- `semesters`
- `categories`
- `fixed_schedules`
- `schedule_events`

### 5.3. ERD

```mermaid
erDiagram
    USERS ||--o{ API_TOKENS : so_huu
    USERS ||--o{ SEMESTERS : tao

    SEMESTERS ||--o{ CATEGORIES : bao_gom
    CATEGORIES ||--o{ FIXED_SCHEDULES : phan_loai
    CATEGORIES ||--o{ SCHEDULE_EVENTS : phan_loai

    USERS {
        bigint id PK
        varchar name
        varchar email UK
        varchar password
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

### 5.4. Lược đồ quan hệ

### Bảng `users`

| Thuộc tính | Kiểu | Ràng buộc |
|---|---|---|
| `id` | bigint | PK |
| `name` | varchar(255) | NOT NULL |
| `email` | varchar(255) | NOT NULL, UNIQUE |
| `password` | varchar(255) | NOT NULL |
| `email_verified_at` | timestamp | NULL |
| `remember_token` | varchar(100) | NULL |
| `created_at` | timestamp | NULL |
| `updated_at` | timestamp | NULL |

### Bảng `api_tokens`

| Thuộc tính | Kiểu | Ràng buộc |
|---|---|---|
| `id` | bigint | PK |
| `user_id` | bigint | FK -> `users.id` |
| `name` | varchar(255) | NULL |
| `token` | varchar(64) | NOT NULL, UNIQUE |
| `last_used_at` | timestamp | NULL |
| `created_at` | timestamp | NULL |
| `updated_at` | timestamp | NULL |

### Bảng `semesters`

| Thuộc tính | Kiểu | Ràng buộc |
|---|---|---|
| `id` | bigint | PK |
| `user_id` | bigint | FK -> `users.id` |
| `name` | varchar(255) | NOT NULL |
| `start_date` | datetime | NOT NULL |
| `end_date` | datetime | NOT NULL |
| `is_active` | boolean | DEFAULT 0 |
| `created_at` | timestamp | NULL |
| `updated_at` | timestamp | NULL |

### Bảng `categories`

| Thuộc tính | Kiểu | Ràng buộc |
|---|---|---|
| `id` | bigint | PK |
| `semester_id` | bigint | FK -> `semesters.id` |
| `name` | varchar(255) | NOT NULL |
| `type` | varchar(100) | NOT NULL |
| `color` | varchar(50) | NOT NULL |
| `meta_data` | text | NULL |
| `created_at` | timestamp | NULL |
| `updated_at` | timestamp | NULL |

Ràng buộc bổ sung:

- `UNIQUE (semester_id, type)` để trong một học kỳ không có hai danh mục cùng loại

### Bảng `fixed_schedules`

| Thuộc tính | Kiểu | Ràng buộc |
|---|---|---|
| `id` | bigint | PK |
| `category_id` | bigint | FK -> `categories.id` |
| `day_of_week` | tinyint unsigned | NOT NULL |
| `start_time_minutes` | smallint unsigned | NOT NULL |
| `end_time_minutes` | smallint unsigned | NOT NULL |
| `location` | varchar(255) | NULL |
| `description` | text | NULL |
| `remind_minutes_before` | int unsigned | DEFAULT 0 |
| `recurrence_rule` | varchar(100) | NULL |
| `meta_data` | text | NULL (Lưu JSON, ví dụ: `{"hourlyWage": 25000}`) |
| `created_at` | timestamp | NULL |
| `updated_at` | timestamp | NULL |

### Bảng `schedule_events`

| Thuộc tính | Kiểu | Ràng buộc |
|---|---|---|
| `id` | bigint | PK |
| `category_id` | bigint | FK -> `categories.id` |
| `title` | varchar(255) | NOT NULL |
| `start_epoch` | datetime | NOT NULL |
| `end_epoch` | datetime | NOT NULL |
| `event_type` | varchar(100) | NOT NULL |
| `is_done` | boolean | DEFAULT 0 |
| `is_override` | boolean | DEFAULT 0 |
| `location` | varchar(255) | NULL |
| `description` | text | NULL |
| `remind_minutes_before` | int unsigned | DEFAULT 0 |
| `recurrence_rule` | varchar(100) | NULL |
| `meta_data` | text | NULL (Lưu JSON, ví dụ: `{"targetFixedScheduleId": 123}` để ghi đè) |
| `created_at` | timestamp | NULL |
| `updated_at` | timestamp | NULL |

### 5.5. Ràng buộc nghiệp vụ

- Mỗi người dùng có nhiều học kỳ, nhưng tại một thời điểm chỉ nên có **một học kỳ đang hoạt động**
- Mỗi danh mục phải thuộc đúng một học kỳ, và từ đó thuộc gián tiếp về đúng một người dùng
- Mỗi lịch cố định và sự kiện phải thuộc đúng một danh mục
- `end_date >= start_date`
- `end_time_minutes > start_time_minutes`
- `end_epoch > start_epoch`
- `day_of_week` chỉ nhận giá trị từ `1` đến `7`

### 5.6. Chuẩn hóa dữ liệu

### Chuẩn 1NF

Hệ thống đạt 1NF vì:

- mỗi bảng có khóa chính riêng
- mỗi cột chỉ lưu một giá trị nguyên tố
- không có nhóm thuộc tính lặp trong cùng một bản ghi

Ví dụ:

- thông tin người dùng nằm riêng ở bảng `users`
- một sự kiện chỉ là một bản ghi trong `schedule_events`

### Chuẩn 2NF

Hệ thống đạt 2NF vì:

- các bảng dùng khóa chính đơn `id`
- mọi thuộc tính không khóa đều phụ thuộc đầy đủ vào khóa chính

Ví dụ:

- trong bảng `categories`, `name`, `type`, `color` phụ thuộc vào `id` của category
- trong bảng `fixed_schedules`, thời gian bắt đầu, kết thúc, địa điểm phụ thuộc vào `id` của lịch cố định

### Chuẩn 3NF

Hệ thống đạt 3NF vì:

- không có phụ thuộc bắc cầu giữa các thuộc tính không khóa
- dữ liệu xác thực, học kỳ, danh mục, lịch cố định và sự kiện được tách thành các bảng độc lập

Ví dụ:

- thông tin token không đặt trong `users` mà tách sang `api_tokens`
- `categories` không lưu `user_id` vì người dùng đã xác định được qua `semester_id`
- `fixed_schedules` và `schedule_events` không lưu `user_id` vì người dùng đã xác định được qua `category_id`

Nhờ đó hệ thống:

- giảm dư thừa dữ liệu
- tránh bất nhất khi cập nhật
- dễ bảo trì và mở rộng

### 5.7. Chỉ mục và khóa ngoại đề xuất

Các chỉ mục quan trọng:

- `users(email)` unique
- `api_tokens(token)` unique
- `categories(semester_id, type)` unique
- `fixed_schedules(category_id, day_of_week)` index
- `schedule_events(category_id, start_epoch, end_epoch)` index

Các khóa ngoại đều nên dùng `ON DELETE CASCADE` để khi xóa đối tượng cha thì dữ liệu con được xóa theo, tránh bản ghi mồ côi.

### 5.8. Câu lệnh SQL tham khảo

```sql
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    email_verified_at TIMESTAMP NULL,
    password VARCHAR(255) NOT NULL,
    remember_token VARCHAR(100) NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL
);

CREATE TABLE api_tokens (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    name VARCHAR(255) NULL,
    token VARCHAR(64) NOT NULL UNIQUE,
    last_used_at TIMESTAMP NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE semesters (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    name VARCHAR(255) NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CHECK (end_date >= start_date)
);

CREATE TABLE categories (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    semester_id BIGINT NOT NULL,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100) NOT NULL,
    color VARCHAR(50) NOT NULL,
    meta_data TEXT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (semester_id) REFERENCES semesters(id) ON DELETE CASCADE,
    UNIQUE KEY uq_categories_semester_type (semester_id, type)
);

CREATE TABLE fixed_schedules (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    category_id BIGINT NOT NULL,
    day_of_week TINYINT UNSIGNED NOT NULL,
    start_time_minutes SMALLINT UNSIGNED NOT NULL,
    end_time_minutes SMALLINT UNSIGNED NOT NULL,
    location VARCHAR(255) NULL,
    description TEXT NULL,
    remind_minutes_before INT UNSIGNED NOT NULL DEFAULT 0,
    recurrence_rule VARCHAR(100) NULL,
    meta_data TEXT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    INDEX idx_fixed_schedules_category_day (category_id, day_of_week),
    CHECK (day_of_week BETWEEN 1 AND 7),
    CHECK (end_time_minutes > start_time_minutes)
);

CREATE TABLE schedule_events (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    category_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    start_epoch DATETIME NOT NULL,
    end_epoch DATETIME NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    is_done BOOLEAN NOT NULL DEFAULT FALSE,
    is_override BOOLEAN NOT NULL DEFAULT FALSE,
    location VARCHAR(255) NULL,
    description TEXT NULL,
    remind_minutes_before INT UNSIGNED NOT NULL DEFAULT 0,
    recurrence_rule VARCHAR(100) NULL,
    meta_data TEXT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    INDEX idx_schedule_events_category_time (category_id, start_epoch, end_epoch),
    CHECK (end_epoch > start_epoch)
);
```

### 5.9. Ghi chú so với schema triển khai thực tế

Schema code hiện tại trong backend có thêm các cột `user_id` ở `categories`, `fixed_schedules`, `schedule_events` để kiểm tra quyền sở hữu và truy vấn thuận tiện hơn. Tuy nhiên, nếu xét theo tiêu chí chuẩn hóa cho môn học thì các cột này là **dư thừa**, vì:

- `semester_id` đã xác định được `user_id`
- `category_id` đã xác định được `semester_id`, từ đó xác định được `user_id`

Vì vậy trong bài nộp nên dùng mô hình đã chuẩn hóa ở trên để lập luận chặt hơn.

## 6. Kết luận

Thiết kế trên phù hợp với hệ thống quản lý lịch cá nhân có học kỳ, danh mục, lịch lặp và sự kiện phát sinh. Sơ đồ Use Case và Activity thể hiện đúng luồng nghiệp vụ chính của người dùng. Cơ sở dữ liệu được tách bảng hợp lý, đạt chuẩn hóa đến **3NF**, hạn chế dư thừa và thuận lợi cho việc phát triển tiếp theo.

## 7. Nguồn đối chiếu trong hệ thống

- `BE/routes/api.php`
- `BE/database/migrations/*`
- `BE/app/Models/*`
- `BE/app/Http/Controllers/Api/*`
- `BE/app/Support/DefaultScheduleSeeder.php`
- `FE/lib/data/datasources/db_helper.dart`
