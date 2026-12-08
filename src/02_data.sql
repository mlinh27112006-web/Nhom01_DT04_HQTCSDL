-- =====================================================================
-- 02_data.sql  |  Sinh du lieu mau DT04 (generate_series + mang tu vung tieng Viet)
-- Tac gia: Thái Nguyên An
-- Quy mo: khoa 20 | hoc_ky 20 | sinh_vien 50 | hoc_phan 30 | hoc_phan_truoc 25
--         lop_hoc_phan 45 | lich_hoc 50 | dang_ky_hoc_phan 260
-- =====================================================================
BEGIN;

-- ---------- 1. KHOA (20 dong): K01..K20 ----------
INSERT INTO khoa (ma_khoa, ten_khoa, van_phong)
SELECT 'K' || LPAD(n::TEXT, 2, '0'),
       (ARRAY['Tin học','Toán học','Vật lý','Ngoại ngữ','Lý luận Chính trị',
              'Hóa học','Sinh học','Địa lý','Ngữ văn','Lịch sử',
              'Tâm lý - Giáo dục','Giáo dục Tiểu học','Giáo dục Mầm non',
              'Giáo dục Thể chất','Âm nhạc - Mỹ thuật','Giáo dục Đặc biệt',
              'Công tác Xã hội','Quản lý Giáo dục','Khoa học Môi trường','Việt Nam học'])[n],
       'Nhà A' || ((n - 1) % 5 + 1) || ' - Phòng ' || (100 + n)
FROM generate_series(1, 20) AS n;

-- ---------- 2. HOC_KY (20 dong): HK01..HK15 DA_KET_THUC, HK16 DANG_MO, HK17..HK20 CHUA_MO ----------
INSERT INTO hoc_ky (ma_hk, nam_hoc, hoc_ky_so, ngay_bat_dau, ngay_ket_thuc, han_huy_dang_ky, trang_thai)
SELECT 'HK' || LPAD(n::TEXT, 2, '0'),
       (2021 + (n - 1) / 3) || '-' || (2022 + (n - 1) / 3),
       ((n - 1) % 3 + 1)::SMALLINT,
       CASE (n - 1) % 3 WHEN 0 THEN make_date(2021 + (n-1)/3,     9,  7)
                        WHEN 1 THEN make_date(2022 + (n-1)/3,     1, 25)
                        ELSE        make_date(2022 + (n-1)/3,     6, 10) END,
       CASE (n - 1) % 3 WHEN 0 THEN make_date(2022 + (n-1)/3,     1, 15)
                        WHEN 1 THEN make_date(2022 + (n-1)/3,     5, 31)
                        ELSE        make_date(2022 + (n-1)/3,     7, 31) END,
       CASE (n - 1) % 3 WHEN 0 THEN make_date(2022 + (n-1)/3,     1,  5)
                        WHEN 1 THEN make_date(2022 + (n-1)/3,     5, 20)
                        ELSE        make_date(2022 + (n-1)/3,     7, 20) END,
       CASE WHEN n <= 15 THEN 'DA_KET_THUC' WHEN n = 16 THEN 'DANG_MO' ELSE 'CHUA_MO' END
FROM generate_series(1, 20) AS n;

-- ---------- 3. SINH_VIEN (50 dong): SV001..SV045 DANG_HOC, SV046..SV050 BAO_LUU ----------
INSERT INTO sinh_vien (ma_sv, ho_ten, ngay_sinh, gioi_tinh, email, khoa_hoc, ma_khoa, trang_thai)
SELECT 'SV' || LPAD(n::TEXT, 3, '0'),
       (ARRAY['Nguyễn','Trần','Lê','Phạm','Huỳnh','Phan','Võ','Đặng','Bùi','Đỗ'])[(n * 3) % 10 + 1]
         || ' ' ||
       CASE WHEN n % 2 = 1
            THEN (ARRAY['Văn','Hữu','Minh','Quốc','Đức'])[(n / 2) % 5 + 1]
            ELSE (ARRAY['Thị','Ngọc','Thanh','Hoài','Phương'])[(n / 2) % 5 + 1] END
         || ' ' ||
       CASE WHEN n % 2 = 1
            THEN (ARRAY['An','Bình','Cường','Dũng','Hải','Hiếu','Khoa','Long','Nam','Phúc','Quân','Sơn','Tuấn','Việt'])[n % 14 + 1]
            ELSE (ARRAY['Anh','Chi','Dung','Hà','Hạnh','Lan','Linh','My','Ngân','Nhung','Trang','Thảo','Vy','Yến'])[n % 14 + 1] END,
       DATE '2003-01-15' + ((n * 53) % 900),
       CASE WHEN n % 2 = 1 THEN 'Nam' ELSE 'Nữ' END,
       'sv' || LPAD(n::TEXT, 3, '0') || '@ued.udn.vn',
       (2021 + (n - 1) % 4)::SMALLINT,
       'K' || LPAD(((n - 1) % 5 + 1)::TEXT, 2, '0'),
       CASE WHEN n <= 45 THEN 'DANG_HOC' ELSE 'BAO_LUU' END
FROM generate_series(1, 50) AS n;

-- ---------- 4. HOC_PHAN (30 dong) ----------
INSERT INTO hoc_phan (ma_hp, ten_hp, so_tin_chi, loai_hp, ma_khoa) VALUES
 ('HP001','Nhập môn Lập trình',3,'BAT_BUOC','K01'),
 ('HP002','Kỹ thuật Lập trình',3,'BAT_BUOC','K01'),
 ('HP003','Cấu trúc Dữ liệu và Giải thuật',4,'BAT_BUOC','K01'),
 ('HP004','Phân tích và Thiết kế Giải thuật',3,'BAT_BUOC','K01'),
 ('HP005','Trí tuệ Nhân tạo nâng cao',3,'TU_CHON','K01'),
 ('HP006','Toán rời rạc',3,'BAT_BUOC','K02'),
 ('HP007','Cơ sở Dữ liệu',4,'BAT_BUOC','K01'),
 ('HP008','Hệ quản trị Cơ sở Dữ liệu',4,'BAT_BUOC','K01'),
 ('HP009','Lập trình Hướng đối tượng',3,'BAT_BUOC','K01'),
 ('HP010','Mạng máy tính',3,'BAT_BUOC','K01'),
 ('HP011','Hệ điều hành',3,'BAT_BUOC','K01'),
 ('HP012','Phát triển Ứng dụng Web',3,'BAT_BUOC','K01'),
 ('HP013','Kiến trúc Phần mềm doanh nghiệp',3,'TU_CHON','K01'),
 ('HP014','Công nghệ Phần mềm',3,'BAT_BUOC','K01'),
 ('HP015','Khai phá Dữ liệu',3,'TU_CHON','K01'),
 ('HP016','Học máy',3,'TU_CHON','K01'),
 ('HP017','An toàn Thông tin',3,'TU_CHON','K01'),
 ('HP018','Lập trình Thiết bị di động',3,'TU_CHON','K01'),
 ('HP019','Giải tích 1',3,'BAT_BUOC','K02'),
 ('HP020','Đại số tuyến tính',3,'BAT_BUOC','K02'),
 ('HP021','Xác suất Thống kê',3,'BAT_BUOC','K02'),
 ('HP022','Vật lý đại cương',2,'BAT_BUOC','K03'),
 ('HP023','Tiếng Anh chuyên ngành',2,'BAT_BUOC','K04'),
 ('HP024','Triết học Mác - Lênin',3,'BAT_BUOC','K05'),
 ('HP025','Kinh tế chính trị Mác - Lênin',2,'BAT_BUOC','K05'),
 ('HP026','Phương pháp nghiên cứu khoa học',2,'BAT_BUOC','K11'),
 ('HP027','Đồ họa máy tính',3,'TU_CHON','K01'),
 ('HP028','Điện toán đám mây',3,'TU_CHON','K01'),
 ('HP029','Phân tích Dữ liệu',3,'TU_CHON','K01'),
 ('HP030','Đồ án chuyên ngành',4,'BAT_BUOC','K01');

-- ---------- 5. HOC_PHAN_TRUOC (25 dong) ----------
-- Chuoi tuyen tinh 5 cap: HP001 -> HP002 -> HP003 -> HP004 -> HP005
-- Chuoi hoi tu da nhanh : HP006 -> HP007 -> HP008 -> HP013 <- HP012
INSERT INTO hoc_phan_truoc (ma_hp, ma_hp_truoc, bat_buoc_dat) VALUES
 ('HP002','HP001',TRUE), ('HP003','HP002',TRUE), ('HP004','HP003',TRUE), ('HP005','HP004',TRUE),
 ('HP007','HP006',TRUE), ('HP008','HP007',TRUE), ('HP013','HP008',TRUE), ('HP013','HP012',TRUE),
 ('HP009','HP002',TRUE), ('HP011','HP003',TRUE), ('HP010','HP011',TRUE), ('HP014','HP009',TRUE),
 ('HP014','HP007',TRUE), ('HP015','HP007',TRUE), ('HP015','HP021',TRUE), ('HP016','HP015',TRUE),
 ('HP016','HP020',FALSE),('HP017','HP010',TRUE), ('HP018','HP009',FALSE),('HP021','HP019',TRUE),
 ('HP027','HP020',TRUE), ('HP028','HP010',TRUE), ('HP029','HP021',TRUE), ('HP029','HP007',FALSE),
 ('HP030','HP014',TRUE);

-- ---------- 6. LOP_HOC_PHAN (45 dong) ----------
-- 6a. 25 lop lich su LHP001..LHP025 (HK11..HK15, moi hoc ky 5 lop, da dong)
INSERT INTO lop_hoc_phan (ma_lhp, ma_hp, ma_hk, ten_nhom, giang_vien, si_so_toi_da, si_so_hien_tai, trang_thai)
SELECT 'LHP' || LPAD(k::TEXT, 3, '0'),
       (ARRAY['HP001','HP006','HP019','HP020','HP023',
              'HP002','HP007','HP021','HP022','HP024',
              'HP003','HP008','HP009','HP011','HP025',
              'HP004','HP010','HP014','HP026','HP027',
              'HP015','HP017','HP018','HP029','HP012'])[k],
       'HK' || (11 + (k - 1) / 5),
       'N01',
       (ARRAY['TS. Lê Văn Hùng','ThS. Trần Thị Mai','TS. Phạm Quốc Bảo','ThS. Nguyễn Hoài Thu',
              'PGS.TS. Võ Minh Tâm','ThS. Đặng Thanh Hà','TS. Bùi Hữu Phước','ThS. Huỳnh Ngọc Lan',
              'TS. Phan Đức Thịnh','ThS. Đỗ Phương Linh'])[(k - 1) % 10 + 1],
       60, 0, 'DA_DONG'
FROM generate_series(1, 25) AS k;

-- 6b. 20 lop dang mo HK16: LHP026..LHP045 (LHP044, LHP045 chi 2 cho de kiem thu R9)
INSERT INTO lop_hoc_phan (ma_lhp, ma_hp, ma_hk, ten_nhom, giang_vien, si_so_toi_da, si_so_hien_tai, trang_thai)
SELECT 'LHP' || LPAD((25 + k)::TEXT, 3, '0'),
       (ARRAY['HP006','HP001','HP002','HP003','HP005','HP013','HP016','HP028','HP030','HP012',
              'HP020','HP019','HP021','HP024','HP025','HP026','HP027','HP007','HP022','HP023'])[k],
       'HK16', 'N01',
       (ARRAY['TS. Lê Văn Hùng','ThS. Trần Thị Mai','TS. Phạm Quốc Bảo','ThS. Nguyễn Hoài Thu',
              'PGS.TS. Võ Minh Tâm','ThS. Đặng Thanh Hà','TS. Bùi Hữu Phước','ThS. Huỳnh Ngọc Lan',
              'TS. Phan Đức Thịnh','ThS. Đỗ Phương Linh'])[(k - 1) % 10 + 1],
       CASE WHEN k >= 19 THEN 2 ELSE 50 END, 0, 'DANG_MO'
FROM generate_series(1, 20) AS k;

-- ---------- 7. LICH_HOC (50 dong) ----------
-- 7a. 25 buoi chinh cua cac lop lich su
INSERT INTO lich_hoc (ma_lhp, thu_trong_tuan, tiet_bat_dau, tiet_ket_thuc, phong_hoc)
SELECT 'LHP' || LPAD(k::TEXT, 3, '0'),
       (2 + k % 6)::SMALLINT,
       (1 + ((k * 3) % 5) * 2)::SMALLINT,
       (2 + ((k * 3) % 5) * 2 + k % 2)::SMALLINT,
       'B' || ((k - 1) % 5 + 1) || '-' || (200 + k)
FROM generate_series(1, 25) AS k
ORDER BY k;

-- 7b. 20 buoi chinh cua cac lop HK16 (LHP026 va LHP037 trung Thu 2 tiet 1-2 de kiem thu R8)
INSERT INTO lich_hoc (ma_lhp, thu_trong_tuan, tiet_bat_dau, tiet_ket_thuc, phong_hoc) VALUES
 ('LHP026',2, 1, 2,'A1-101'), ('LHP027',3, 1, 3,'A1-102'), ('LHP028',4, 7, 9,'A2-201'),
 ('LHP029',3, 7, 9,'A2-202'), ('LHP030',5, 7, 9,'A2-203'), ('LHP031',2, 7, 9,'A3-301'),
 ('LHP032',3,10,12,'A3-302'), ('LHP033',4,10,12,'A3-303'), ('LHP034',5,10,12,'A4-401'),
 ('LHP035',4, 1, 3,'A4-402'), ('LHP036',5, 1, 2,'A1-103'), ('LHP037',2, 1, 2,'A1-104'),
 ('LHP038',6, 3, 5,'A5-501'), ('LHP039',4, 4, 5,'A5-502'), ('LHP040',5, 3, 4,'A5-503'),
 ('LHP041',3, 4, 5,'A1-105'), ('LHP042',7, 7, 9,'A2-204'), ('LHP043',6, 9,11,'A3-304'),
 ('LHP044',5, 7, 8,'A5-504'), ('LHP045',6, 5, 6,'A5-505');

-- 7c. 5 buoi thuc hanh bo sung cho LHP026..LHP030
INSERT INTO lich_hoc (ma_lhp, thu_trong_tuan, tiet_bat_dau, tiet_ket_thuc, phong_hoc) VALUES
 ('LHP026',6, 7, 8,'LAB-01'), ('LHP027',6, 1, 2,'LAB-02'), ('LHP028',7, 1, 2,'LAB-03'),
 ('LHP029',7, 3, 4,'LAB-04'), ('LHP030',7, 5, 6,'LAB-05');

-- ---------- 8. DANG_KY_HOC_PHAN (260 dong = 210 lich su + 46 HK16 + 4 lap day) ----------
INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, thoi_gian_dk, diem_tong_ket, trang_thai, ghi_chu)
SELECT 'SV' || LPAD(i::TEXT, 3, '0'),
       'LHP' || LPAD((((i * 7 + j * 4) % 25) + 1)::TEXT, 3, '0'),
       (hk.ngay_bat_dau - 14)::TIMESTAMP + INTERVAL '8 hours' + ((i * 11 + j) % 600) * INTERVAL '1 minute',
       CASE WHEN (i + j) % 11 = 0
            THEN ROUND(((i * 7 + j * 3) % 40) / 10.0, 2)
            ELSE ROUND(5 + ((i * 13 + j * 17) % 50) / 10.0, 2) END,
       CASE WHEN (i + j) % 11 = 0 THEN 'KHONG_DAT' ELSE 'DA_DAT' END,
       'Dữ liệu lịch sử ' || hk.ma_hk
FROM generate_series(1, 35) AS i
CROSS JOIN generate_series(0, 5) AS j
JOIN lop_hoc_phan lhp ON lhp.ma_lhp = 'LHP' || LPAD((((i * 7 + j * 4) % 25) + 1)::TEXT, 3, '0')
JOIN hoc_ky hk ON hk.ma_hk = lhp.ma_hk
WHERE j <= CASE WHEN i <= 32 THEN 5 ELSE 4 END
ORDER BY i, j;

INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, thoi_gian_dk, diem_tong_ket, trang_thai, ghi_chu)
SELECT 'SV036', x.ma_lhp, (hk.ngay_bat_dau - 14)::TIMESTAMP + INTERVAL '9 hours', x.diem, 'DA_DAT',
       'Dữ liệu lịch sử ' || hk.ma_hk
FROM (VALUES ('LHP001', 7.50), ('LHP006', 8.00), ('LHP011', 6.80)) AS x(ma_lhp, diem)
JOIN lop_hoc_phan lhp ON lhp.ma_lhp = x.ma_lhp
JOIN hoc_ky hk ON hk.ma_hk = lhp.ma_hk;

INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, thoi_gian_dk, trang_thai, ghi_chu)
SELECT v.ma_sv, v.ma_lhp,
       TIMESTAMP '2026-08-25 08:00:00' + (ROW_NUMBER() OVER (ORDER BY v.ma_sv, v.ma_lhp)) * INTERVAL '37 minutes',
       'DA_DANG_KY', 'Đăng ký trực tuyến'
FROM (VALUES
    ('SV001','LHP027'), ('SV001','LHP035'), ('SV002','LHP035'), ('SV002','LHP036'),
    ('SV003','LHP036'), ('SV003','LHP037'), ('SV004','LHP037'), ('SV004','LHP039'),
    ('SV005','LHP039'), ('SV005','LHP027'), ('SV006','LHP040'), ('SV006','LHP041'),
    ('SV007','LHP041'), ('SV007','LHP026'), ('SV008','LHP027'), ('SV008','LHP035'),
    ('SV009','LHP035'), ('SV009','LHP036'), ('SV010','LHP035'), ('SV010','LHP037'),
    ('SV011','LHP036'), ('SV011','LHP037'), ('SV012','LHP037'), ('SV012','LHP040'),
    ('SV013','LHP039'), ('SV013','LHP040'), ('SV014','LHP026'), ('SV014','LHP027'),
    ('SV015','LHP041'), ('SV015','LHP026'), ('SV016','LHP026'), ('SV016','LHP027'),
    ('SV017','LHP027'), ('SV017','LHP035'), ('SV018','LHP035'), ('SV018','LHP036'),
    ('SV019','LHP037'), ('SV019','LHP039'), ('SV020','LHP039'), ('SV020','LHP040'),
    ('SV021','LHP040'), ('SV021','LHP041'), ('SV022','LHP040'), ('SV022','LHP041'),
    ('SV023','LHP041'), ('SV023','LHP026')
) AS v(ma_sv, ma_lhp);

INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, thoi_gian_dk, trang_thai, ghi_chu) VALUES
 ('SV024','LHP044','2026-08-26 07:30:00','DA_DANG_KY','Đăng ký trực tuyến'),
 ('SV026','LHP044','2026-08-26 07:31:00','DA_DANG_KY','Đăng ký trực tuyến'),
 ('SV027','LHP045','2026-08-26 07:32:00','DA_DANG_KY','Đăng ký trực tuyến'),
 ('SV029','LHP045','2026-08-26 07:33:00','DA_DANG_KY','Đăng ký trực tuyến');

-- ---------- 9. DONG BO SI SO (R9/R11) ----------
UPDATE lop_hoc_phan lhp
SET si_so_hien_tai = (SELECT COUNT(*) FROM dang_ky_hoc_phan dk
                      WHERE dk.ma_lhp = lhp.ma_lhp AND dk.trang_thai <> 'DA_HUY');

COMMIT;
