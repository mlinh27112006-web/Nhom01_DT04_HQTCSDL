# Hướng dẫn đẩy Git & Lịch trình làm việc (08/12/2026 – 20/12/2026)

## 1. Mốc thời gian đẩy Git bắt buộc (Bắt đầu 08/12 – Hạn cuối 19–20/12/2026)
- **Đợt 1 (08/12/2026 – Bắt đầu làm Git):** Nhóm trưởng (Tô Thị Mai Linh) tạo repo GitHub chung và mời 5 thành viên. Cả 6 thành viên `git clone` về máy, cấu hình tài khoản cá nhân và push commit đầu tiên trên file `nhat_ky/TVx_....md` của mình.
- **Đợt 2 (10/12 – 12/12/2026 – Đẩy lược đồ & dữ liệu):** TV2 (Hào) và TV3 (An) push `01_schema.sql` và `02_data.sql`; các thành viên cập nhật nhật ký tiến độ.
- **Đợt 3 (13/12 – 15/12/2026 – Đẩy mã nguồn SQL/PL/pgSQL):** Từng thành viên tự commit & push phần đối tượng đứng tên `-- Tac gia:` của mình (`03_queries_views.sql`, `04_procedures.sql`, `05_functions.sql`, `06_triggers.sql`).
- **Đợt 4 (16/12 – 18/12/2026 – Đẩy kiểm thử, sao lưu & Slide):** Từng người push ca kiểm thử cá nhân vào `07_tests.sql` (`43/43 ĐẠT`), TV6 hoàn tất sao lưu `nhom01.backup` và cả nhóm hoàn thiện Slide phân công.
- **Đợt 5 (19/12 – 20/12/2026 – HẠN CUỐI CHỐT GIT & QUAY VIDEO):**
  - **19/12/2026:** Họp Google Meet quay video thuyết trình + demo 15 phút (mỗi người thuyết minh phần của mình).
  - **Trước 21:00 ngày 20/12/2026 (Hạn cuối):** Tất cả 6 thành viên commit & push nhật ký cá nhân hoàn chỉnh lần cuối; Nhóm trưởng xuất `git_log.txt` để đóng gói nộp bài chuẩn bị thi ngày `24/12/2026`.

## 2. Thiết lập lần đầu (Ngày 08/12/2026 – mỗi người tự chạy trên máy)
```bash
git config --global user.name "Họ Tên Của Bạn"
git config --global user.email "email_cua_ban@gmail.com"
git clone https://github.com/<ten-nhom>/Nhom01_DT04_HQTCSDL.git
cd Nhom01_DT04_HQTCSDL
```

## 3. Lệnh cập nhật và đẩy file của mình (mỗi đợt push)
```bash
git pull --rebase
# Chỉ chỉnh sửa file nhat_ky/TVx_....md hoặc phần code của MÌNH
git add nhat_ky/TVx_....md
git commit -m "nhat ky: TVx <Ten> - cap nhat tien do ngay dd/12"
git push
```

## 4. Nhóm trưởng (Tô Thị Mai Linh): xuất lịch sử commit hạn cuối 20/12/2026
```bash
git pull --rebase
git log --pretty=format:"%h | %an | %ad | %s" --date=short > nhat_ky/git_log.txt
```
