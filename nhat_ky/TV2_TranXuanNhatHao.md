# Nhật ký làm việc cá nhân – Trần Xuân Nhật Hào

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Trần Xuân Nhật Hào – 3120221167
- **Vai trò:** Thành viên 2
- **Đối tượng phụ trách chính:** sp_huy_dang_ky_hoc_phan; fn_tinh_tong_tin_chi_hk; ERD và Mục 3.1–3.2 của báo cáo; Slide 4, 8 (trái)
- **Bắt đầu đẩy Git:** 11/12/2026   |   **Hạn cuối hoàn thành:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## 1. Tiến độ theo đợt công việc

| Đợt | Thời gian | Công việc của cá nhân | Công việc chung của nhóm |
|---|---|---|---|
| 0 | 06/12 – 07/12/2026 | Tham gia khảo sát nghiệp vụ, phân tích thực thể và nhận phân công 4 bảng danh mục, thủ tục hủy & hàm tính tín chỉ. | Nhận đề tài DT04, thống nhất 13 quy tắc `R1..R13` và chốt phân công 6 thành viên. |
| 1 | **11/12/2026** | Clone repo Git về máy cá nhân, cấu hình tài khoản Git và push nhật ký khởi động đợt 1. | Tạo repo GitHub chung, phân quyền 6 thành viên và bắt đầu đẩy Git. |
| 2–3 | 11/12 – 15/12/2026 | **11/12:** Push 4 bảng danh mục (`01_schema.sql`) và sơ đồ ERD.<br>**14/12:** Viết và push `sp_huy_dang_ky_hoc_phan` (`04_procedures.sql`) và `fn_tinh_tong_tin_chi_hk` (`05_functions.sql`). | Hoàn thiện lược đồ 8 bảng, dữ liệu 260 dòng, 7 truy vấn, 2 view, 3 thủ tục, 4 hàm, 3 trigger trên Git. |
| 4 | 16/12 – 18/12/2026 | Viết ca kiểm thử (`07_tests.sql`), biên soạn Mục 3.1–3.2 (giải thích thuộc tính dẫn xuất `si_so_hien_tai`), hoàn thiện Slide 4 & Slide 8 (trái) và push lên Git. | Chạy 43 ca kiểm thử ĐẠT, sao lưu `nhom01.backup`, hoàn thiện báo cáo PDF và Slide 12 trang. |
| 5 | **19/12 – 20/12/2026** *(Hạn cuối)* | **19/12:** Tham gia họp Google Meet quay video thuyết trình & demo 15p.<br>**20/12:** Commit/push nhật ký cá nhân hoàn chỉnh lần cuối trước hạn cuối. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Thống nhất cấu trúc 4 bảng danh mục (`khoa`, `hoc_ky`, `sinh_vien`, `hoc_phan`) và các quy tắc toàn vẹn với cả nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — clone repository GitHub về máy cá nhân, cập nhật và push nhật ký cá nhân đợt 1.
- **Ngày 11/12/2026:** Hoàn thiện phần 4 bảng danh mục trong `01_schema.sql`, xuất sơ đồ ERD 8 bảng trên pgAdmin 4 và push lên Git.
- **Ngày 14/12/2026:** Viết và push thủ tục `sp_huy_dang_ky_hoc_phan` cùng hàm `fn_tinh_tong_tin_chi_hk` (`STABLE`) lên Git.
- **Ngày 17/12/2026:** Đẩy ca kiểm thử vào `07_tests.sql`, hoàn thiện Mục 3.1–3.2 báo cáo và cập nhật Slide 4, Slide 8 (trái).
- **Ngày 19/12/2026:** Tham gia họp Google Meet quay video thuyết trình (Slide 4, 8 trái) và demo sơ đồ ERD + thủ tục hủy đăng ký.
- **Ngày 20/12/2026 (Hạn cuối):** Rà soát và push bản nhật ký cá nhân hoàn chỉnh lên Git.

## 2. Câu hỏi tự ôn cho vấn đáp (phần mình đứng tên)

1. `sp_huy_dang_ky_hoc_phan` kiểm tra hạn hủy dựa vào cột nào? Sĩ số giảm bằng cách nào khi thủ tục không có lệnh `UPDATE lop_hoc_phan`?
2. `fn_tinh_tong_tin_chi_hk` khai báo `STABLE` vì sao? Tính những trạng thái đăng ký nào?
3. Vì sao `si_so_hien_tai` là thuộc tính dẫn xuất phi chuẩn hóa có chủ đích và nhóm bảo đảm nhất quán thế nào?
4. Giải thích một ràng buộc `CHECK` hoặc khóa ngoại trong `01_schema.sql`.

*(Lưu ý: Khi vấn đáp 5 phút ngày 24/12/2026, giảng viên sẽ hỏi trực tiếp trên đối tượng có dòng `-- Tac gia: Trần Xuân Nhật Hào` và có thể yêu cầu sửa nhanh một điều kiện tại chỗ).*

## 3. Tự xác nhận

- [x] Tôi đã đọc, hiểu và chạy được các đối tượng ở mục “Đối tượng phụ trách chính”.
- [x] Tôi tự cập nhật nhật ký và commit bằng tài khoản Git cá nhân từ ngày 08/12/2026 đến hạn cuối 20/12/2026.
- [x] Thông tin trong nhật ký này đúng với công việc tôi đã làm.

Xác nhận: **Trần Xuân Nhật Hào** – ngày 20/12/2026
- 11/12: Clone repo, cấu hình Git, đọc 01_schema.sql (Phần 1: 4 bảng danh mục).
- 11/12: Chạy thử 01_schema.sql thành công trên PostgreSQL 18 (8 bảng), xuất ERD 8 bảng (hinh_anh/ERD_8_bang.png).
