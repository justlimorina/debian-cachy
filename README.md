# debian-cachy

Tự động build kernel [CachyOS](https://github.com/CachyOS/linux) thành gói `.deb` cho Debian (`amd64`) bằng GitHub Actions và phát hành qua [Releases](../../releases).

## Thông số bản build

- **Kiến trúc:** `amd64` (`x86_64` generic, biên dịch bằng GCC)
- **Mã nguồn:** bản release ổn định mới nhất từ `CachyOS/linux` + config chuẩn từ `CachyOS/linux-cachyos`
- **CPU Scheduler:** `bore` (mặc định, áp patch từ `CachyOS/kernel-patches`) hoặc `eevdf`
- **Tối ưu bật sẵn:** `CONFIG_CACHY`, `1000Hz`, TCP `BBR` + `fq`
- **Tắt để build gọn trên CI:** `RUST`, `DEBUG_INFO`, `BTF`

## Cài đặt trên Debian

1. Vào tab **Releases**, tải hai file `linux-image-*.deb` và `linux-headers-*.deb` vào một thư mục trống (không cần tải/cài `linux-libc-dev_*.deb` trên máy dùng bình thường).
2. Cài đặt và khởi động lại:
   ```bash
   sudo apt install ./linux-image-*.deb ./linux-headers-*.deb
   sudo reboot
   ```
3. Kiểm tra sau khi boot:
   ```bash
   uname -r
   ```

> **Lưu ý Secure Boot:** Kernel tự build không có chữ ký Microsoft/Debian. Nếu máy đang bật Secure Boot, cần tắt trong BIOS/UEFI hoặc tự ký (MOK) trước khi khởi động vào kernel mới.

## Gỡ cài đặt (Rollback)

Nếu kernel mới gặp lỗi, chọn kernel Debian cũ trong menu GRUB rồi gỡ:
```bash
sudo apt remove 'linux-image-*-cachyos' 'linux-headers-*-cachyos'
```

## Tự build

### Trên GitHub Actions
1. Fork repo này và bật **Actions**.
2. Vào tab **Actions** -> **Build Debian CachyOS Kernel** -> **Run workflow**:
   - `cachy_tag`: để trống để tự lấy bản ổn định mới nhất, hoặc điền tag cụ thể (vd `cachyos-7.3.8-1`).
   - `scheduler`: `bore` hoặc `eevdf`.
   - `localversion`: hậu tố phiên bản (mặc định `-cachyos`).
3. Thời gian build khoảng 1–1.5 giờ trên runner `ubuntu-latest`. Cron tự động chạy mỗi Chủ Nhật (`00:00 UTC`) và tự bỏ qua nếu bản mới nhất đã được release.

### Trên máy local (Debian / Ubuntu)
```bash
./scripts/build.sh [cachy_tag] [scheduler] [localversion]
# Ví dụ:
./scripts/build.sh "" bore -cachyos
```
