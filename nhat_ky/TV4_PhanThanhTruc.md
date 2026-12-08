# Nhật ký làm việc cá nhân – Phan Thanh Trúc

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Phan Thanh Trúc – 3120224161
- **Vai trò:** Thành viên 4
- **Đối tượng phụ trách chính:** fn_kiem_tra_trung_lich; fn_goi_y_lop_hoc_phan; Mục 4.3 của báo cáo; Slide 9
- **Bắt đầu đẩy Git:** 08/12/2026   |   **Hạn cuối hoàn thành:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## 1. Tiến độ theo đợt công việc

| Đợt | Thời gian | Công việc của cá nhân | Công việc chung của nhóm |
|---|---|---|---|
| 0 | 06/12 – 07/12/2026 | Tham gia khảo sát nghiệp vụ, phân tích điều kiện lọc lớp học phần và nhận phân công nhóm hàm `CLO3`. | Nhận đề tài DT04, thống nhất 13 quy tắc `R1..R13` và chốt phân công 6 thành viên. |
| 1 | **08/12/2026** | Clone repo Git về máy cá nhân, cấu hình tài khoản Git và push nhật ký khởi động đợt 1. | Tạo repo GitHub chung, phân quyền 6 thành viên và bắt đầu đẩy Git. |
| 2–3 | 10/12 – 15/12/2026 | **14–15/12:** Viết và push hàm vô hướng `fn_kiem_tra_trung_lich` (`STABLE`) và hàm trả về bảng `fn_goi_y_lop_hoc_phan` (`RETURNS TABLE`, `STABLE`) lên `05_functions.sql`. | Hoàn thiện lược đồ 8 bảng, dữ liệu 260 dòng, 7 truy vấn, 2 view, 3 thủ tục, 4 hàm, 3 trigger trên Git. |
| 4 | 16/12 – 18/12/2026 | Viết 5 ca kiểm thử hàm (`07_tests.sql`), biên soạn Mục 4.3 báo cáo (phân tích `IMMUTABLE/STABLE/VOLATILE`), hoàn thiện Slide 9 và push lên Git. | Chạy 43 ca kiểm thử ĐẠT, sao lưu `nhom01.backup`, hoàn thiện báo cáo PDF và Slide 12 trang. |
| 5 | **19/12 – 20/12/2026** *(Hạn cuối)* | **19/12:** Tham gia họp Google Meet quay video thuyết trình & demo 15p.<br>**20/12:** Commit/push nhật ký cá nhân hoàn chỉnh lần cuối trước hạn cuối. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Phân tích 5 tầng điều kiện lọc cho hàm gợi ý lớp học phần và chốt phân công với cả nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — clone repository GitHub về máy cá nhân, cập nhật và push nhật ký cá nhân đợt 1.
- **Ngày 15/12/2026:** Hoàn thiện và push `fn_kiem_tra_trung_lich` cùng `fn_goi_y_lop_hoc_phan` (`RETURNS TABLE`, `STABLE`) vào `05_functions.sql` trên Git.
- **Ngày 17/12/2026:** Đẩy 5 ca kiểm thử vào `07_tests.sql`, hoàn thiện Mục 4.3 báo cáo (chuẩn hóa giải thích nhãn `STABLE`) và cập nhật Slide 9.
- **Ngày 19/12/2026:** Tham gia họp Google Meet quay video thuyết trình Slide 9 và demo `SELECT * FROM fn_goi_y_lop_hoc_phan('SV037', 'HK16')`.
- **Ngày 20/12/2026 (Hạn cuối):** Rà soát và push bản nhật ký cá nhân hoàn chỉnh lên Git.

## 2. Câu hỏi tự ôn cho vấn đáp (phần mình đứng tên)

1. Vì sao `fn_kiem_tra_trung_lich` và `fn_goi_y_lop_hoc_phan` khai báo `STABLE` mà không phải `IMMUTABLE` hay `VOLATILE`?
2. `fn_goi_y_lop_hoc_phan` trả về bảng thế nào (`RETURNS TABLE`, `RETURN QUERY`)? Vì sao dùng `NOT EXISTS` lồng nhau để kiểm tra học phần học trước?
3. Nhãn `IMMUTABLE / STABLE / VOLATILE` ảnh hưởng gì đến Query Planner? Hàm `STABLE` có lưu đệm kết quả giữa các lần gọi không?
4. Giải thích một dòng bất kỳ trong `fn_kiem_tra_trung_lich`.

*(Lưu ý: Khi vấn đáp 5 phút ngày 24/12/2026, giảng viên sẽ hỏi trực tiếp trên đối tượng có dòng `-- Tac gia: Phan Thanh Trúc` và có thể yêu cầu sửa nhanh một điều kiện tại chỗ).*

## 3. Tự xác nhận

- [x] Tôi đã đọc, hiểu và chạy được các đối tượng ở mục “Đối tượng phụ trách chính”.
- [x] Tôi tự cập nhật nhật ký và commit bằng tài khoản Git cá nhân từ ngày 08/12/2026 đến hạn cuối 20/12/2026.
- [x] Thông tin trong nhật ký này đúng với công việc tôi đã làm.

Xác nhận: **Phan Thanh Trúc** – ngày 20/12/2026
