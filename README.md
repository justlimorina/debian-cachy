# Debian CachyOS Kernel Automator 🚀

Dự án tự động tải **Mã nguồn CachyOS Linux Kernel** từ bản release chính thức của `CachyOS/linux`, áp dụng cấu hình chuẩn từ `CachyOS/linux-cachyos` (tuỳ chọn patch **BORE Scheduler**, **BBRv3**, **1000Hz**), đóng gói thành các file `.deb` cho **Debian** bằng **GitHub Actions**, và phát hành lên **GitHub Releases**.

---

## 📌 Cách hoạt động

```mermaid
graph TD
    A[CachyOS/linux Release Tarball] --> C[Biên dịch Kernel trên GitHub Actions]
    B[CachyOS Config & BORE Patch] --> C
    C -->|make bindeb-pkg| D[Tạo gói .deb]
    D -->|Auto Publish| E[GitHub Release .deb]
    E -->|Download & Install| F[Debian OS]
```

---

## ⚡ Cách kích hoạt Build tự động trên GitHub

1. Push thay đổi lên GitHub Repository của bạn:
   ```bash
   git add .
   git commit -m "Fix kernel build source, config, and packaging"
   git push
   ```

2. Truy cập GitHub Repository -> tab **Actions** -> chọn **Build Debian CachyOS Kernel**.

3. Nhấn **Run workflow** và điền các thông số:
   - **CachyOS/linux release tag**: Để trống để tự lấy bản ổn định mới nhất, hoặc điền tag cụ thể (vd: `cachyos-7.3.8-1`).
   - **CPU Scheduler**: `bore` hoặc `eevdf`.
   - **Kernel Suffix**: `-cachyos`.

4. Nhấn **Run workflow** và chờ GitHub Actions đóng gói (hoặc để cron chạy tự động mỗi Chủ Nhật nếu có bản mới).

---

## 📥 Cách cài đặt trên Debian

Sau khi GitHub Actions build hoàn tất, truy cập tab **Releases** để tải các file `.deb` về:

```bash
cd ~/Downloads
sudo dpkg -i linux-image-*.deb linux-headers-*.deb
sudo update-grub
sudo reboot
```

Kiểm tra kernel sau khi reboot:
```bash
uname -r
# Kết quả sẽ có dạng: 7.3.8-cachyos
```
