# Nhật ký làm việc cá nhân – Tô Thị Mai Linh

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Tô Thị Mai Linh – 3120224088
- **Vai trò:** Nhóm trưởng (Thành viên 5)
- **Đối tượng phụ trách chính:** trg_before_ins_dang_ky; trg_after_ins_upd_del_dang_ky; fn_dieu_chinh_si_so; View & Q1–Q3; Slide 6 (trái), 10 (trái), 12
- **Bắt đầu đẩy Git:** 08/12/2026   |   **Hạn cuối hoàn thành:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## 1. Tiến độ theo đợt công việc

| Đợt | Thời gian | Công việc của cá nhân | Công việc chung của nhóm |
|---|---|---|---|
| 0 | 06/12 – 07/12/2026 | **Nhóm trưởng:** Chủ trì họp nhóm thống nhất 13 quy tắc `R1..R13` và chốt bảng phân công công việc đồng đều cho 6 thành viên. | Nhận đề tài DT04, khảo sát nghiệp vụ đăng ký tín chỉ và chốt phân công. |
| 1 | **08/12/2026** | Tạo repo GitHub chung `Nhom01_DT04_HQTCSDL`, phân quyền 5 thành viên còn lại, đẩy commit khung dự án và nhật ký khởi động đợt 1. | Cả nhóm `git clone` và bắt đầu làm việc trên Git cá nhân. |
| 2–3 | 10/12 – 15/12/2026 | **13/12:** Viết và push `vw_thoi_khoa_bieu_sv` cùng truy vấn Q1–Q3 (`03_queries_views.sql`).<br>**15/12:** Viết và push 2 trigger trên `dang_ky_hoc_phan` + hàm `fn_dieu_chinh_si_so` (`06_triggers.sql`). | Hoàn thiện lược đồ 8 bảng, dữ liệu 260 dòng, 7 truy vấn, 2 view, 3 thủ tục, 4 hàm, 3 trigger trên Git. |
| 4 | 16/12 – 18/12/2026 | Chủ trì ghép và chạy toàn bộ 43 ca kiểm thử (`07_tests.sql`) trên PostgreSQL 18; hoàn thiện Mục 4.1.1, 4.4.1, tổng hợp báo cáo PDF và Slide 6 (trái), 10 (trái), 12. | Chạy 43 ca kiểm thử ĐẠT, sao lưu `nhom01.backup`, hoàn thiện báo cáo PDF và Slide 12 trang. |
| 5 | **19/12 – 20/12/2026** *(Hạn cuối)* | **19/12:** Tổ chức Google Meet, chia sẻ màn hình demo trực tiếp để cả nhóm quay video 15p.<br>**20/12 (Hạn cuối):** Push nhật ký chốt, xuất `git_log.txt` và đóng gói `NHOM01_DT04.zip`. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Chủ trì chốt bảng phân công 6 thành viên và quy chuẩn đặt tên đối tượng CSDL cho toàn nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — tạo repository GitHub `Nhom01_DT04_HQTCSDL`, mời 5 thành viên vào repo và đẩy commit khởi tạo cùng nhật ký đợt 1.
- **Ngày 13/12/2026:** Hoàn thiện và push khung nhìn `vw_thoi_khoa_bieu_sv` cùng 3 truy vấn Q1–Q3 (`03_queries_views.sql`) lên Git.
- **Ngày 15/12/2026:** Hoàn thiện và push 2 trigger `trg_before_ins_dang_ky`, `trg_after_ins_upd_del_dang_ky` và hàm `fn_dieu_chinh_si_so` (`06_triggers.sql`) lên Git.
- **Ngày 18/12/2026:** Chủ trì chạy kiểm thử tuần tự `01_schema.sql` đến `07_tests.sql` trên PostgreSQL 18 (43/43 ca ĐẠT), tổng hợp báo cáo PDF và Slide 6 (trái), 10 (trái), 12.
- **Ngày 19/12/2026:** Host Google Meet, chia sẻ màn hình chạy demo trực tiếp để cả nhóm quay video thuyết trình 15 phút.
- **Ngày 20/12/2026 (Hạn cuối):** Push bản nhật ký cá nhân hoàn chỉnh, chạy `git log` xuất `git_log.txt` và kiểm tra toàn bộ gói nộp `NHOM01_DT04.zip`.

## 2. Câu hỏi tự ôn cho vấn đáp (phần mình đứng tên)

1. Trigger 2 xử lý trường hợp đổi lớp (`UPDATE OF trang_thai, ma_lhp`) thế nào thông qua `fn_dieu_chinh_si_so`?
2. Vì sao Trigger 2 không gây vòng lặp vô hạn (infinite recursion)?
3. Trigger 1 dùng `NEW` để kiểm tra những quy tắc nào (`R4–R9`)? Vì sao chỉ kiểm tra khi `NEW.trang_thai = 'DA_DANG_KY'`?
4. Giải thích sự khác biệt giữa `BEFORE` và `AFTER` trong thiết kế hai trigger này.

*(Lưu ý: Khi vấn đáp 5 phút ngày 24/12/2026, giảng viên sẽ hỏi trực tiếp trên đối tượng có dòng `-- Tac gia: Tô Thị Mai Linh` và có thể yêu cầu sửa nhanh một điều kiện tại chỗ).*

## 3. Tự xác nhận

- [x] Tôi đã đọc, hiểu và chạy được các đối tượng ở mục “Đối tượng phụ trách chính”.
- [x] Tôi tự cập nhật nhật ký và commit bằng tài khoản Git cá nhân từ ngày 08/12/2026 đến hạn cuối 20/12/2026.
- [x] Thông tin trong nhật ký này đúng với công việc tôi đã làm.

Xác nhận: **Tô Thị Mai Linh** – ngày 20/12/2026
