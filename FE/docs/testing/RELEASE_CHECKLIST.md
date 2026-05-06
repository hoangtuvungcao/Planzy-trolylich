# Release Checklist

## Trạng thái xác minh gần nhất

Ngày cập nhật: 02/04/2026

- `flutter analyze`: PASS
- `flutter test`: PASS
- `flutter build web --no-wasm-dry-run --no-tree-shake-icons`: PASS
- `PATH="$(pwd)/.local-linux-toolchain:$PATH" flutter build linux`: PASS
- `flutter build apk --release`: PASS

## Artifact

- `build/web`
- `build/linux/x64/release/bundle/tro_ly_lich`
- `build/app/outputs/flutter-apk/app-release.apk`

## Kiểm tra tay nên chạy trước khi phát hành

- mở `Timeline` trên màn hình nhỏ và kiểm tra không còn overflow
- mở `Quick Add` ở 4 loại lịch và thử preset
- kiểm tra `Khe trống vàng` và `Radar tải lịch` có hiện đúng khi có dữ liệu
- kiểm tra tìm kiếm, lọc nhanh và dashboard
- kiểm tra nhắc lịch sau khi thêm mục mới
