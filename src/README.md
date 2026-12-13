# Đề tài 04 (DT04): Hệ thống CSDL Đăng ký Học phần – PostgreSQL 18

## 1. Cấu trúc thư mục `src/` (chạy tuần tự từ 01 đến 07)
1. `01_schema.sql`: 8 bảng (khóa chính, khóa ngoại, `NOT NULL`, `CHECK`, `UNIQUE`, chỉ mục).
2. `02_data.sql`: dữ liệu mẫu (`khoa` 20, `hoc_ky` 20, `sinh_vien` 50, `hoc_phan` 30, `hoc_phan_truoc` 25, `lop_hoc_phan` 45, `lich_hoc` 50, `dang_ky_hoc_phan` 260).
3. `03_queries_views.sql`: 1 view thường, 1 materialized view, 7 truy vấn (có `WITH RECURSIVE`).
4. `04_procedures.sql`: `sp_dang_ky_hoc_phan` (khóa theo sinh viên bằng advisory lock, quy tắc R13 giới hạn 25 tín chỉ/học kỳ), `sp_huy_dang_ky_hoc_phan`, `sp_mo_lop_hoc_phan_hang_loat`.
5. `05_functions.sql`: `fn_tinh_tong_tin_chi_hk`, `fn_kiem_tra_giao_tiet`, `fn_kiem_tra_trung_lich`, `fn_goi_y_lop_hoc_phan`. Hai hàm đầu nay được thủ tục dùng thật.
6. `06_triggers.sql`: `trg_before_ins_dang_ky` (R4–R9, chặn cả INSERT trực tiếp), `trg_after_ins_upd_del_dang_ky` (INSERT / UPDATE OF trang_thai, ma_lhp / DELETE), `trg_before_upd_lop_hp` (R12) và hàm phụ `fn_dieu_chinh_si_so`.
7. `07_tests.sql`: 43 ca kiểm thử, mọi ca ghi dữ liệu đều hoàn tác (`RB001`), chạy lại nhiều lần không đổi dữ liệu.

## 2. Chạy tuần tự (`psql`)
```bash
createdb -U postgres qldkhp_dt04
for f in 01_schema 02_data 03_queries_views 04_procedures 05_functions 06_triggers 07_tests; do
  psql -U postgres -d qldkhp_dt04 -v ON_ERROR_STOP=1 -f $f.sql
done
```

## 3. Sao lưu và phục hồi
```bash
pg_dump -U postgres -Fc -d qldkhp_dt04 -f nhom01.backup
createdb -U postgres qldkhp_dt04_restore
pg_restore -U postgres -d qldkhp_dt04_restore nhom01.backup
```
(Tệp `nhom01.backup` nằm cùng cấp với thư mục `src/` trong gói nộp.)

## 4. Demo đồng thời bằng 2 phiên psql (minh chứng chống trùng lịch)
Mở 2 cửa sổ psql cùng CSDL. Hai lớp LHP026 và LHP037 cùng học Thứ 2, tiết 1–2.
```sql
-- Phiên A
BEGIN;
CALL sp_dang_ky_hoc_phan('SV036', 'LHP026', NULL, NULL);   -- chưa COMMIT
-- Phiên B (chạy ngay sau đó): bị chờ do advisory lock theo sinh viên
CALL sp_dang_ky_hoc_phan('SV036', 'LHP037', NULL, NULL);
-- Phiên A:
COMMIT;
-- Phiên B tự chạy tiếp và báo: LỖI BƯỚC 3 [TRUNG_LICH_HOC] (U0003)
-- Dọn dữ liệu sau demo:
DELETE FROM dang_ky_hoc_phan WHERE ma_sv='SV036' AND ma_lhp='LHP026';
```
Trước khi sửa, phiên B đăng ký thành công LHP037 và sinh viên bị trùng lịch.
