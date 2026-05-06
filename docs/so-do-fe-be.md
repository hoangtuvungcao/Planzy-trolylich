# Sơ đồ FE và BE

Tài liệu này tổng hợp sơ đồ use case và activity cho hệ thống lịch gồm:

- `FE`: Flutter app với luồng đăng nhập, xem lịch, dashboard, quick add, search, profile, thông báo.
- `BE`: Laravel API với các nhóm chức năng `auth`, `semester`, `category`, `fixed-schedule`, `event`.

## FE Use Case

```mermaid
flowchart LR
    guest["Actor: Khách"]
    user["Actor: Người dùng"]
    notify["Actor phụ: Dịch vụ thông báo"]

    subgraph FE["Frontend Flutter"]
        uc_login(("Đăng nhập"))
        uc_register(("Đăng ký"))
        uc_restore(("Khôi phục phiên"))
        uc_timeline(("Xem timeline ngày/tuần/tháng"))
        uc_dashboard(("Xem dashboard"))
        uc_quickadd(("Thêm nhanh lịch/sự kiện"))
        uc_search(("Tìm kiếm và lọc lịch"))
        uc_profile(("Xem/cập nhật hồ sơ"))
        uc_notifications(("Bật và đồng bộ nhắc nhở"))
        uc_logout(("Đăng xuất"))
    end

    guest --> uc_login
    guest --> uc_register

    user --> uc_restore
    user --> uc_timeline
    user --> uc_dashboard
    user --> uc_quickadd
    user --> uc_search
    user --> uc_profile
    user --> uc_notifications
    user --> uc_logout

    notify --> uc_notifications

    uc_login --> uc_timeline
    uc_register --> uc_timeline
    uc_quickadd --> uc_timeline
    uc_profile --> uc_timeline
```

## FE Activity

```mermaid
flowchart TD
    start([Bắt đầu app])
    init[Khoi tao DI, SessionController, Router]
    session{Da co token?}
    restore[Goi AuthService.restoreSession]
    authOk{Session hop le?}
    loginScreen[Hien thi Login/Register]
    submitAuth[Nguoi dung nhap thong tin va gui]
    authApi[Goi API /login hoac /register]
    authResult{Thanh cong?}
    saveSession[Luu token va user]
    home[Dieu huong vao TimelinePage]
    loadTimeline[TimelineBloc LoadTimeline]
    loadData[Goi active semester, categories,<br/>fixed schedules, events]
    merge[Map lich co dinh + expand recurrence + merge event]
    render[Render Timeline, Dashboard, Search]
    choose{Nguoi dung thao tac gi?}
    quickAdd[Mo Quick Add]
    validate{Hop le?}
    saveItem[Luu fixed schedule hoac event]
    syncReminder[Dong bo nhac nho]
    refresh[RefreshTimeline va cap nhat UI]
    profile[Mo Profile va cap nhat thong tin]
    search[Mo Search va loc ket qua]
    logout[Dang xuat va xoa session]
    endLogin([Ket thuc o man hinh auth])
    endHome([Ket thuc phien lam viec])

    start --> init --> session
    session -- Co --> restore --> authOk
    session -- Khong --> loginScreen
    authOk -- Khong --> loginScreen
    authOk -- Co --> home
    loginScreen --> submitAuth --> authApi --> authResult
    authResult -- That bai --> loginScreen
    authResult -- Thanh cong --> saveSession --> home
    loginScreen --> endLogin

    home --> loadTimeline --> loadData --> merge --> render --> choose
    choose -- Them nhanh --> quickAdd --> validate
    validate -- Khong --> quickAdd
    validate -- Co --> saveItem --> syncReminder --> refresh --> render
    choose -- Cap nhat profile --> profile --> render
    choose -- Tim kiem/loc --> search --> render
    choose -- Dang xuat --> logout --> loginScreen
    choose -- Xem lich/dashboard --> render
    render --> endHome
```

## BE Use Case

```mermaid
flowchart LR
    guest["Actor: Khách"]
    user["Actor: Người dùng đã xác thực"]
    fe["Actor phụ: Frontend Flutter"]

    subgraph BE["Backend Laravel API"]
        be_auth(("Đăng ký / đăng nhập / đăng xuất"))
        be_me(("Xem và cập nhật hồ sơ"))
        be_semester(("Quản lý học kỳ"))
        be_category(("Quản lý danh mục"))
        be_fixed(("Quản lý lịch cố định"))
        be_event(("Quản lý sự kiện"))
        be_guard(("Xác thực API token"))
        be_seed(("Seed dữ liệu mặc định"))
    end

    guest --> be_auth
    user --> be_me
    user --> be_semester
    user --> be_category
    user --> be_fixed
    user --> be_event
    fe --> be_guard

    be_auth --> be_seed
    be_me --> be_guard
    be_semester --> be_guard
    be_category --> be_guard
    be_fixed --> be_guard
    be_event --> be_guard
```

## BE Activity

```mermaid
flowchart TD
    start([Nhan request API])
    cors[Di qua middleware CORS]
    protected{Route can auth?}
    token[Doc Bearer token va tim ApiToken]
    tokenOk{Token hop le?}
    reject401[Tra ve 401]
    controller[Chuyen vao controller]
    validate[Validate payload]
    valid{Payload hop le?}
    reject422[Tra ve loi validate]
    action{Loai nghiep vu?}

    authReg[Register user]
    authLogin[Login user]
    seed[Seed semester va category mac dinh neu can]
    issue[Cap plain token va luu hash]

    semesterFlow[Tao/list/kich hoat hoc ky]
    categoryFlow[Tao/list/cap nhat mau danh muc]
    fixedFlow[Tao/list/sua/xoa lich co dinh]
    eventFlow[Tao/list/sua/xoa su kien]
    profileFlow[Xem hoac cap nhat profile]

    transform[Chuyen model sang JSON qua ApiTransformer]
    success[Tra JSON 2xx]
    end([Ket thuc])

    start --> cors --> protected
    protected -- Co --> token --> tokenOk
    tokenOk -- Khong --> reject401 --> end
    tokenOk -- Co --> controller
    protected -- Khong --> controller

    controller --> validate --> valid
    valid -- Khong --> reject422 --> end
    valid -- Co --> action

    action -- Register --> authReg --> seed --> issue --> transform
    action -- Login --> authLogin --> seed --> issue --> transform
    action -- Profile --> profileFlow --> transform
    action -- Semester --> semesterFlow --> transform
    action -- Category --> categoryFlow --> transform
    action -- FixedSchedule --> fixedFlow --> transform
    action -- Event --> eventFlow --> transform

    transform --> success --> end
```

## Ghi chú phạm vi

- `FE activity` tập trung vào luồng chính từ mở app tới thao tác thêm lịch và đồng bộ nhắc nhở.
- `BE activity` mô tả pipeline API tổng quát, dùng chung cho các controller trong `routes/api.php`.
- Nếu cần, có thể tách tiếp thành sơ đồ chi tiết hơn cho từng module như `Auth`, `Quick Add`, `Timeline Merge`, `Event CRUD`.

## Nguồn đối chiếu

- `FE`: `FE/lib/main.dart`, `FE/lib/presentation/pages/*.dart`, `FE/lib/presentation/bloc/timeline_bloc.dart`, `FE/lib/presentation/widgets/quick_add/quick_add_bottom_sheet.dart`
- `BE`: `BE/routes/api.php`, `BE/app/Http/Controllers/Api/*.php`
