# Nhật ký làm việc cá nhân – Võ Thị Thanh Ngân

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Võ Thị Thanh Ngân – 3120223127
- **Vai trò:** Thành viên 1
- **Đối tượng phụ trách chính:** sp_dang_ky_hoc_phan; Chương 1–2 của báo cáo; Mục 5.1 (lập luận thứ tự kiểm tra); Mục 5.3 (đồng thời); Slide 1, 2, 3, 7
- **Bắt đầu đẩy Git:** 08/12/2026   |   **Hạn cuối hoàn thành:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## 1. Tiến độ theo đợt công việc

| Đợt | Thời gian | Công việc của cá nhân | Công việc chung của nhóm |
|---|---|---|---|
| 0 | 06/12 – 07/12/2026 | Tham gia khảo sát nghiệp vụ, đề xuất quy tắc kiểm tra 4 bước và nhận phân công nhiệm vụ. | Nhận đề tài DT04, thống nhất 13 quy tắc `R1..R13` và chốt phân công 6 thành viên. |
| 1 | **08/12/2026** | Clone repo Git về máy cá nhân, cấu hình tài khoản Git và push nhật ký khởi động đợt 1. | Tạo repo GitHub chung, phân quyền 6 thành viên và bắt đầu đẩy Git. |
| 2–3 | 10/12 – 15/12/2026 | Viết và push thủ tục `sp_dang_ky_hoc_phan` (Bước 0 khóa advisory lock theo SV, Bước 1–4 với mã lỗi `U0001–U0005`, quy tắc R13) lên `04_procedures.sql`. | Hoàn thiện lược đồ 8 bảng, dữ liệu 260 dòng, 7 truy vấn, 2 view, 3 thủ tục, 4 hàm, 3 trigger trên Git. |
| 4 | 16/12 – 18/12/2026 | Viết ca kiểm thử thủ tục đăng ký (`07_tests.sql`), hoàn thiện Chương 1–2, Mục 5.1, 5.3 báo cáo và Slide 1, 2, 3, 7; push lên Git. | Chạy 43 ca kiểm thử ĐẠT, sao lưu `nhom01.backup`, hoàn thiện báo cáo PDF và Slide 12 trang. |
| 5 | **19/12 – 20/12/2026** *(Hạn cuối)* | **19/12:** Tham gia họp Google Meet quay video thuyết trình & demo 15p.<br>**20/12:** Rà soát lần cuối và commit/push nhật ký cá nhân hoàn chỉnh trước hạn cuối. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Khảo sát nghiệp vụ đăng ký học phần tín chỉ, thống nhất bộ 13 quy tắc `R1–R13` và bảng phân công với cả nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — clone repository GitHub về máy cá nhân, cập nhật và push nhật ký cá nhân đợt 1.
- **Ngày 14/12/2026:** Hoàn thiện và push mã nguồn thủ tục `sp_dang_ky_hoc_phan` (có Bước 0 `pg_advisory_xact_lock` theo sinh viên, kiểm tra 4 bước `U0001–U0004` và quy tắc R13 tối đa 25 tín chỉ/HK `U0005`).
- **Ngày 17/12/2026:** Đẩy các ca kiểm thử của `sp_dang_ky_hoc_phan` vào `07_tests.sql`, hoàn thiện Chương 1–2, Mục 5.1, 5.3 báo cáo và Slide 1, 2, 3, 7.
- **Ngày 19/12/2026:** Tham gia họp Google Meet quay video thuyết trình (Slide 1, 2, 3, 7) và chạy demo trực tiếp `CALL sp_dang_ky_hoc_phan`.
- **Ngày 20/12/2026 (Hạn cuối):** Kiểm tra lại toàn bộ phần mình đứng tên và push bản nhật ký cá nhân hoàn chỉnh lên Git.

## 2. Câu hỏi tự ôn cho vấn đáp (phần mình đứng tên)

1. Vì sao Bước 0 dùng `pg_advisory_xact_lock` theo sinh viên mà không chỉ dùng `SELECT ... FOR UPDATE` ở Bước 4?
2. Thứ tự 4 bước kiểm tra được chọn vì sao? Đổi thứ tự thì thông báo lỗi thay đổi thế nào?
3. Quy tắc R13 (tối đa 25 tín chỉ/học kỳ) được kiểm tra ở đâu, gọi hàm nào, trả mã lỗi gì (`U0005`)?
4. Giải thích một dòng bất kỳ trong khối `EXCEPTION` của thủ tục `sp_dang_ky_hoc_phan`.

*(Lưu ý: Khi vấn đáp 5 phút ngày 24/12/2026, giảng viên sẽ hỏi trực tiếp trên đối tượng có dòng `-- Tac gia: Võ Thị Thanh Ngân` và có thể yêu cầu sửa nhanh một điều kiện tại chỗ).*

## 3. Tự xác nhận

- [x] Tôi đã đọc, hiểu và chạy được các đối tượng ở mục “Đối tượng phụ trách chính”.
- [x] Tôi tự cập nhật nhật ký và commit bằng tài khoản Git cá nhân từ ngày 08/12/2026 đến hạn cuối 20/12/2026.
- [x] Thông tin trong nhật ký này đúng với công việc tôi đã làm.

Xác nhận: **Võ Thị Thanh Ngân** – ngày 20/12/2026
