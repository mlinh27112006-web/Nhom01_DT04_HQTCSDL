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
| 5 | 20/12/2026 *(Hạn cuối)* | **20/12:** Commit/push nhật ký cá nhân hoàn chỉnh lần cuối trước hạn cuối. | Quay video demo 15p, chốt lịch sử Git (`git_log.txt`) và đóng gói `NHOM01_DT04.zip` chuẩn bị thi `24/12`. |

### Chi tiết các mốc ngày thực hiện:
- **Ngày 07/12/2026:** Thống nhất cấu trúc 4 bảng danh mục (`khoa`, `hoc_ky`, `sinh_vien`, `hoc_phan`) và các quy tắc toàn vẹn với cả nhóm.
- **Ngày 08/12/2026:** Bắt đầu làm Git — clone repository GitHub về máy cá nhân, cập nhật và push nhật ký cá nhân đợt 1.
- **Ngày 11/12/2026:** Hoàn thiện phần 4 bảng danh mục trong `01_schema.sql`, xuất sơ đồ ERD 8 bảng trên pgAdmin 4 và push lên Git.
- **Ngày 14/12/2026:** Viết và push thủ tục `sp_huy_dang_ky_hoc_phan` cùng hàm `fn_tinh_tong_tin_chi_hk` (`STABLE`) lên Git.
- **Ngày 17/12/2026:** Đẩy ca kiểm thử vào `07_tests.sql`, hoàn thiện Mục 3.1–3.2 báo cáo và cập nhật Slide 4, Slide 8 (trái).
- **Ngày 20/12/2026 (Hạn cuối):** Rà soát và push bản nhật ký cá nhân hoàn chỉnh lên Git.

- 14/12: Kiểm thử sp_huy_dang_ky_hoc_phan (hủy thành công, sĩ số LHP027 6→5, lỗi KHONG_TIM_THAY khi đăng ký đã hủy) và fn_tinh_tong_tin_chi_hk (SV001/HK16: 6 trước hủy, 3 sau hủy; lỗi SV_KHONG_TON_TAI, HOC_KY_KHONG_TON_TAI): đều đạt. Hai đối tượng đã có trong 04_procedures.sql và 05_functions.sql.
