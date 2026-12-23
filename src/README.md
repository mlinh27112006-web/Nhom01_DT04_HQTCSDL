# DT04 – Đăng ký học phần (mở rộng lược đồ quan_ly_sinh_vien) – PostgreSQL 18

Chạy lần lượt trên CSDL trống (lưu ý: 01_schema.sql xóa các bảng cùng tên nếu đã có):

    createdb -U postgres qldkhp_dt04
    for %f in (01_schema 02_data 03_queries_views 04_procedures 05_functions 06_triggers 07_tests) do psql -U postgres -d qldkhp_dt04 -v ON_ERROR_STOP=1 -f %f.sql

Linux/macOS: `for f in 0*.sql; do psql -d qldkhp_dt04 -v ON_ERROR_STOP=1 -f $f; done`

Phục hồi: `createdb -U postgres qldkhp_restore` rồi `pg_restore -U postgres --no-owner -d qldkhp_restore nhom01.backup`

## Demo (trên dữ liệu mới nạp)

    CALL sp_dang_ky_hoc_phan('24CT003','LHP111',NULL,NULL);  -- thành công
    CALL sp_dang_ky_hoc_phan('24CT003','LHP105',NULL,NULL);  -- thiếu học phần trước
    CALL sp_dang_ky_hoc_phan('24CT003','LHP114',NULL,NULL);  -- trùng lịch
    CALL sp_dang_ky_hoc_phan('24CT003','LHP119',NULL,NULL);  -- hết sĩ số
    SELECT * FROM fn_goi_y_lop_hoc_phan('24CT003','2026-1'); -- 9 lớp (sau khi đã đăng ký LHP111)
    DELETE FROM dang_ky_hoc WHERE mssv='24CT003' AND ma_lhp='LHP111';  -- dọn demo

Đồng thời: phiên A `BEGIN;` rồi đăng ký LHP111 (chưa COMMIT); phiên B đăng ký LHP114 sẽ chờ, A `COMMIT` thì B báo trùng lịch.
