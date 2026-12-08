# Nhật ký làm việc chung – Nhóm 01 – DT04 (Git: 08/12 – 20/12/2026 | Thi: 24/12/2026)

## 1. Tiến độ theo timeline thực tế

| Giai đoạn / Đợt | Thời gian | Nội dung công việc | Người thực hiện | Minh chứng |
|---|---|---|---|---|
| **Khởi động** *(Đã xong)* | 06/12 – 07/12/2026 | Nhận đề tài DT04 (Đăng ký học phần – PostgreSQL 18), phân tích nghiệp vụ tín chỉ, thống nhất 13 quy tắc `R1..R13` và chốt bảng phân công công việc đồng đều cho 6 thành viên. | Cả nhóm (Tô Thị Mai Linh – Nhóm trưởng – chủ trì) | Bảng quy tắc `R1..R13`, Bảng phân công 6 thành viên |
| **Đợt 1 (Bắt đầu Git)** | **08/12/2026** | Nhóm trưởng tạo repo GitHub chung, phân quyền 6 thành viên. Cả nhóm `git clone`, cấu hình tài khoản cá nhân và đẩy commit nhật ký khởi động đợt 1. | Cả nhóm (6 thành viên tự push trên tài khoản riêng) | Lịch sử commit khởi tạo ngày `08/12/2026` |
| **Đợt 2 (Lược đồ & Dữ liệu)** | 10/12 – 12/12/2026 | Thiết kế lược đồ 8 bảng 3NF (`01_schema.sql`), xuất sơ đồ ERD trên pgAdmin 4, sinh dữ liệu mẫu xác định 260 giao dịch (`02_data.sql`) và push lên Git. | TV2 (Trần Xuân Nhật Hào) & TV3 (Thái Nguyên An) | `01_schema.sql`, `02_data.sql`, ảnh ERD 8 bảng |
| **Đợt 3 (Lập trình SQL/PL/pgSQL)** | 13/12 – 15/12/2026 | Cài đặt và push 7 truy vấn (có `WITH RECURSIVE`), 2 khung nhìn (gồm Materialized View), 3 thủ tục lưu trữ, 4 hàm định nghĩa sẵn và 3 trigger lên Git. | Ngân (thủ tục ĐK), Hào (thủ tục hủy & hàm TC), An (thủ tục mở lớp & hàm giao tiết), Trúc (2 hàm), Linh (View, Q1–Q3 & 2 trigger ĐK), Ngọc (MV, Q4–Q6 & trigger LHP) | `03_queries_views.sql`, `04_procedures.sql`, `05_functions.sql`, `06_triggers.sql` |
| **Đợt 4 (Kiểm thử, Backup & Slide)** | 16/12 – 18/12/2026 | Tích hợp 43 ca kiểm thử tự động (`07_tests.sql`), sao lưu `pg_dump -Fc` (`nhom01.backup`), phục hồi `pg_restore`; hoàn thiện từng trang Slide phân công và báo cáo PDF. | Cả nhóm (Linh chủ trì chạy test & ghép báo cáo; Ngọc phụ trách sao lưu/phục hồi) | `07_tests.sql` (`43/43 ĐẠT`), `nhom01.backup`, Slide 12 trang, Báo cáo PDF |
| **Đợt 5 (Hạn cuối Git & Quay Video)** | **19/12 – 20/12/2026** | • **19/12:** Họp Google Meet quay video thuyết trình + demo 15 phút (mỗi người thuyết minh phần mình).<br>• **20/12 (Hạn cuối):** Cả nhóm commit & push nhật ký cá nhân lần cuối; Nhóm trưởng xuất `git_log.txt` và đóng gói `NHOM01_DT04.zip`. | Cả nhóm (6 thành viên) | Video demo 15 phút, `git_log.txt`, `NHOM01_DT04.zip` |
| **Ngày thi cuối kỳ** | **24/12/2026** | Báo cáo thuyết trình 15 phút (10p slide + 5p demo trực tiếp trên PostgreSQL 18), vấn đáp cá nhân 5 phút và nộp bài lên `itedu.com.vn`. | Cả nhóm (6 thành viên cùng báo cáo & vấn đáp) | Bài thi nộp chính thức trên `itedu.com.vn` |

## 2. Bảng đóng góp & Phân công Slide thuyết trình

| STT | Họ tên | MSSV | Đối tượng phụ trách chính | Trang Slide phụ trách | Tỷ lệ | File nhật ký cá nhân |
|---|---|---|---|---|---|---|
| 1 | Võ Thị Thanh Ngân | 3120223127 | `sp_dang_ky_hoc_phan`; Chương 1–2; Mục 5.1 & 5.3 báo cáo | Slide 1, 2, 3, 7 | 16,6% | `TV1_VoThiThanhNgan.md` |
| 2 | Trần Xuân Nhật Hào | 3120221167 | `sp_huy_dang_ky_hoc_phan`; `fn_tinh_tong_tin_chi_hk`; ERD & Mục 3.1–3.2 | Slide 4, 8 (trái) | 16,6% | `TV2_TranXuanNhatHao.md` |
| 3 | Thái Nguyên An | 3120224001 | `sp_mo_lop_hoc_phan_hang_loat`; `fn_kiem_tra_giao_tiet`; `02_data.sql` | Slide 5, 8 (phải) | 16,6% | `TV3_ThaiNguyenAn.md` |
| 4 | Phan Thanh Trúc | 3120224161 | `fn_kiem_tra_trung_lich`; `fn_goi_y_lop_hoc_phan`; Mục 4.3 báo cáo | Slide 9 | 16,6% | `TV4_PhanThanhTruc.md` |
| 5 | Tô Thị Mai Linh *(Nhóm trưởng)* | 3120224088 | `trg_before_ins_dang_ky`; `trg_after_ins_upd_del_dang_ky`; `fn_dieu_chinh_si_so`; View & Q1–Q3 | Slide 6 (trái), 10 (trái), 12 | 17% | `TV5_ToThiMaiLinh.md` |
| 6 | Trương Hồng Ngọc | 3120224101 | `trg_before_upd_lop_hp`; Materialized View; Q4–Q6 (đệ quy); Sao lưu & phục hồi | Slide 6 (phải), 10 (phải), 11 | 16,6% | `TV6_TruongHongNgoc.md` |
