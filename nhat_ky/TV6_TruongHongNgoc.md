# Nhật ký làm việc cá nhân – Trương Hồng Ngọc

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Trương Hồng Ngọc – 3120224101
- **Vai trò:** Thành viên 6
- **Đối tượng phụ trách chính:** trg_before_upd_lop_hp; Materialized View mv_thong_ke_dang_ky_lhp; Q4–Q6 (đệ quy); Sao lưu & phục hồi; Slide 6 (phải), 10 (phải), 11
- **Bắt đầu đẩy Git:** 08/12/2026   |   **Hạn cuối hoàn thành:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## 1. Tiến độ theo đợt công việc

| Đợt | Thời gian | Công việc của cá nhân | Công việc chung của nhóm |
|---|---|---|---|
| 0 | 06/12 – 07/12/2026 | Tham gia khảo sát nghiệp vụ và nhận phân công Materialized View, truy vấn đệ quy Q6, Trigger 3 và sao lưu/phục hồi. | Nhận đề tài DT04, thống nhất 13 quy tắc `R1..R13` và chốt phân công 6 thành viên. |
| 1 | **08/12/2026** | Clone repo Git về máy cá nhân, cấu hình tài khoản Git và push nhật ký khởi động đợt 1. | Tạo repo GitHub chung, phân quyền 6 thành viên và bắt đầu đẩy Git. |
| 2–3 | 10/12 – 15/12/2026 | **14/12:** Viết và push `mv_thong_ke_dang_ky_lhp` + Q4–Q6 đệ quy `WITH RECURSIVE` (`03_queries_views.sql`).<br>**15/12:** Viết và push `trg_before_upd_lop_hp` (`06_triggers.sql`). | Hoàn thiện lược đồ 8 bảng, dữ liệu 260 dòng, 7 truy vấn, 2 view, 3 thủ tục, 4 hàm, 3 trigger trên Git. |
| 4 | 16/12 – 18/12/2026 | Viết ca kiểm thử MV & Trigger 3 (`07_tests.sql`), xuất sao lưu `pg_dump -Fc` (`nhom01.backup`), phục hồi thử `pg_restore`, hoàn thiện Chương 6–7 báo cáo và Slide 6 (phải), 10 (phải), 11. | Chạy 43 ca kiểm thử ĐẠT, sao lưu `nhom01.backup`, hoàn thiện báo cáo PDF và Slide 12 trang. |
| 5 | **19/12 – 20/12/2026** *(Hạn cuối)* | **19/12:** Tham gia họp Google Meet quay video thuyết trình & demo 15p.<br>**20/12:** Commit/push nhật ký cá nhân hoàn chỉnh lần cuối trước hạn cuối. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Thống nhất thiết kế truy vấn đệ quy `WITH RECURSIVE` cho cây học phần học trước và quy trình sao lưu với cả nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — clone repository GitHub về máy cá nhân, cập nhật và push nhật ký cá nhân đợt 1.
- **Ngày 14/12/2026:** Hoàn thiện và push `mv_thong_ke_dang_ky_lhp` (kèm `UNIQUE INDEX`) và truy vấn Q4–Q6 (`03_queries_views.sql`) lên Git.
- **Ngày 15/12/2026:** Viết và push trigger `trg_before_upd_lop_hp` (`BEFORE UPDATE`, dùng `OLD`/`NEW`) trong `06_triggers.sql` lên Git.
- **Ngày 18/12/2026:** Chạy `pg_dump -Fc` tạo tệp sao lưu `nhom01.backup`, diễn tập phục hồi sang CSDL trống bằng `pg_restore`, hoàn thiện Chương 6–7 báo cáo và Slide 6 (phải), 10 (phải), 11.
- **Ngày 19/12/2026:** Tham gia họp Google Meet quay video thuyết trình (Slide 6 phải, 10 phải, 11) và demo truy vấn đệ quy + Trigger 3.
- **Ngày 20/12/2026 (Hạn cuối):** Rà soát và push bản nhật ký cá nhân hoàn chỉnh lên Git.

## 2. Câu hỏi tự ôn cho vấn đáp (phần mình đứng tên)

1. Trigger 3 (`trg_before_upd_lop_hp`) chặn những trường hợp nào bằng `OLD/NEW`? Vì sao chỉ kiểm tra khi giảm `si_so_toi_da`?
2. Vì sao `Materialized View` bị cũ cho tới khi `REFRESH`? `REFRESH CONCURRENTLY` cần điều kiện gì?
3. Truy vấn đệ quy Q6 hoạt động thế nào (Anchor & Recursive)? Điều kiện dừng ở đâu?
4. `pg_dump -Fc` khác `pg_dump` dạng SQL thuần thế nào? Phục hồi sang CSDL trống bằng lệnh nào?

*(Lưu ý: Khi vấn đáp 5 phút ngày 24/12/2026, giảng viên sẽ hỏi trực tiếp trên đối tượng có dòng `-- Tac gia: Trương Hồng Ngọc` và có thể yêu cầu sửa nhanh một điều kiện tại chỗ).*

## 3. Tự xác nhận

- [x] Tôi đã đọc, hiểu và chạy được các đối tượng ở mục “Đối tượng phụ trách chính”.
- [x] Tôi tự cập nhật nhật ký và commit bằng tài khoản Git cá nhân từ ngày 08/12/2026 đến hạn cuối 20/12/2026.
- [x] Thông tin trong nhật ký này đúng với công việc tôi đã làm.

Xác nhận: **Trương Hồng Ngọc** – ngày 20/12/2026
