# Nhật ký làm việc cá nhân – Võ Thị Thanh Ngân

- **Nhóm:** Nhóm 01 – Đề tài 04 (DT04): Đăng ký học phần, Hệ quản trị CSDL (31241283)
- **Họ tên / MSSV:** Võ Thị Thanh Ngân – 3120223127
- **Vai trò:** Thành viên 1
- **Đối tượng phụ trách chính:** sp_dang_ky_hoc_phan; Chương 1–2 của báo cáo; Mục 5.1 (lập luận thứ tự kiểm tra); Mục 5.3 (đồng thời); Slide 1, 2, 3, 7
- **Bắt đầu đẩy Git:** 08/12/2026   |   **Hạn cuối theo kế hoạch:** 19–20/12/2026   |   **Ngày thi:** 24/12/2026

## Tiến độ thực tế

| Ngày | Công việc của cá nhân |
|---|---|
| 08/12/2026 | Khởi tạo nhật ký, đẩy mã nguồn thủ tục đăng ký học phần và kiểm thử lên Git. |
| 23/12/2026 | Cập nhật thủ tục `sp_dang_ky_hoc_phan` và 8 ca kiểm thử trong thư mục cá nhân theo lược đồ 12 bảng (sau hạn kế hoạch). |

## Nội dung thủ tục phụ trách

- Bước 0: khóa advisory lock theo sinh viên để các yêu cầu đăng ký của cùng một người chạy lần lượt.
- Bước 1: kiểm tra sinh viên, lớp học phần, học kỳ, trùng môn và giới hạn 25 tín chỉ.
- Bước 2: kiểm tra học phần học trước.
- Bước 3: kiểm tra trùng lịch.
- Bước 4: khóa dòng lớp học phần và kiểm tra sĩ số.