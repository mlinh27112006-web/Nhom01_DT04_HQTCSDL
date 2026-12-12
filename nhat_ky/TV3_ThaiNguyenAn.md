# Nhật ký làm việc cá nhân – Thái Nguyên An

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Thái Nguyên An – 3120224001
- **Vai trò:** Thành viên 3
- **Đối tượng phụ trách chính:** sp_mo_lop_hoc_phan_hang_loat; fn_kiem_tra_giao_tiet; 02_data.sql; Mục 3.3 báo cáo; Slide 5, 8 (phải)
- **Bắt đầu đẩy Git:** 08/12/2026   |   **Hạn cuối hoàn thành:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## 1. Tiến độ theo đợt công việc

| Đợt | Thời gian | Công việc của cá nhân | Công việc chung của nhóm |
|---|---|---|---|
| 0 | 06/12 – 07/12/2026 | Tham gia khảo sát nghiệp vụ, thiết kế bẫy dữ liệu mẫu và nhận phân công 4 bảng nghiệp vụ, `02_data.sql`, thủ tục mở lớp & hàm giao tiết. | Nhận đề tài DT04, thống nhất 13 quy tắc `R1..R13` và chốt phân công 6 thành viên. |
| 1 | **08/12/2026** | Clone repo Git về máy cá nhân, cấu hình tài khoản Git và push nhật ký khởi động đợt 1. | Tạo repo GitHub chung, phân quyền 6 thành viên và bắt đầu đẩy Git. |
| 2–3 | 10/12 – 15/12/2026 | **12/12:** Push 4 bảng nghiệp vụ (`01_schema.sql`) và `02_data.sql` (260 giao dịch xác định).<br>**15/12:** Viết và push `sp_mo_lop_hoc_phan_hang_loat` & `fn_kiem_tra_giao_tiet` (`IMMUTABLE STRICT`). | Hoàn thiện lược đồ 8 bảng, dữ liệu 260 dòng, 7 truy vấn, 2 view, 3 thủ tục, 4 hàm, 3 trigger trên Git. |
| 4 | 16/12 – 18/12/2026 | Viết 12 ca kiểm thử (`07_tests.sql`), biên soạn Mục 3.3 báo cáo, hoàn thiện Slide 5 & Slide 8 (phải) và push lên Git. | Chạy 43 ca kiểm thử ĐẠT, sao lưu `nhom01.backup`, hoàn thiện báo cáo PDF và Slide 12 trang. |
| 5 | **19/12 – 20/12/2026** *(Hạn cuối)* | **19/12:** Tham gia họp Google Meet quay video thuyết trình & demo 15p.<br>**20/12:** Commit/push nhật ký cá nhân hoàn chỉnh lần cuối trước hạn cuối. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Thống nhất bộ bẫy dữ liệu kiểm thử cho 8 bảng với cả nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — clone repository GitHub về máy cá nhân, cập nhật và push nhật ký cá nhân đợt 1.
- **Ngày 12/12/2026:** Hoàn thiện 4 bảng nghiệp vụ trong `01_schema.sql` và tệp `02_data.sql` (260 giao dịch sinh bằng `generate_series` xác định), push lên Git. Đã kiểm tra: 4 bảng và 02_data.sql đã có trên repo, chạy thử không lỗi.
- **Ngày 15/12/2026:** Viết và push thủ tục `sp_mo_lop_hoc_phan_hang_loat` (dùng `DEFAULT`, `INOUT`, `FOREACH`) và hàm `fn_kiem_tra_giao_tiet` (`IMMUTABLE STRICT`) lên Git.
- **Ngày 17/12/2026:** Đẩy 12 ca kiểm thử vào `07_tests.sql`, hoàn thiện Mục 3.3 báo cáo và cập nhật Slide 5, Slide 8 (phải).
- **Ngày 19/12/2026:** Tham gia họp Google Meet quay video thuyết trình (Slide 5, 8 phải) và demo dữ liệu 260 dòng + mở lớp hàng loạt.
- **Ngày 20/12/2026 (Hạn cuối):** Rà soát và push bản nhật ký cá nhân hoàn chỉnh lên Git.

## 2. Câu hỏi tự ôn cho vấn đáp (phần mình đứng tên)

1. `sp_mo_lop_hoc_phan_hang_loat` dùng `FOREACH` và `pg_advisory_xact_lock` ra sao? Vì sao có tính nguyên tử (all-or-nothing)?
2. `fn_kiem_tra_giao_tiet` khai báo `IMMUTABLE` và `STRICT` nghĩa là gì? Vì sao trả về `NULL` khi có tham số `NULL`?
3. Giải thích điều kiện giao tiết `GREATEST(bd1, bd2) <= LEAST(kt1, kt2)` với một ví dụ biên (chạm tiết).
4. `02_data.sql` dùng `generate_series` và công thức xác định để sinh dữ liệu giao dịch thế nào?

*(Lưu ý: Khi vấn đáp 5 phút ngày 24/12/2026, giảng viên sẽ hỏi trực tiếp trên đối tượng có dòng `-- Tac gia: Thái Nguyên An` và có thể yêu cầu sửa nhanh một điều kiện tại chỗ).*

## 3. Tự xác nhận

- [x] Tôi đã đọc, hiểu và chạy được các đối tượng ở mục “Đối tượng phụ trách chính”.
- [x] Tôi tự cập nhật nhật ký và commit bằng tài khoản Git cá nhân từ ngày 08/12/2026 đến hạn cuối 20/12/2026.
- [x] Thông tin trong nhật ký này đúng với công việc tôi đã làm.

Xác nhận: **Thái Nguyên An** – ngày 20/12/2026
