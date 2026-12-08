-- =====================================================================
-- 03_queries_views.sql  |  Truy van nghiep vu & Khung nhin (CLO1)
-- Phan 1 (View thuong + Q1, Q2, Q3)           : Thanh vien 5
-- Phan 2 (Materialized View + Q4, Q5, Q6 de quy): Thanh vien 6 (Truong Hong Ngoc)
-- =====================================================================

-- ===================== PHAN 1: THANH VIEN 5 ============================

-- Tac gia: Tô Thị Mai Linh
CREATE OR REPLACE VIEW vw_thoi_khoa_bieu_sv AS
SELECT
    dk.ma_sv,
    sv.ho_ten,
    lhp.ma_hk,
    lhp.ma_lhp,
    hp.ma_hp,
    hp.ten_hp,
    hp.so_tin_chi,
    lhp.ten_nhom,
    lhp.giang_vien,
    lh.thu_trong_tuan,
    lh.tiet_bat_dau,
    lh.tiet_ket_thuc,
    lh.phong_hoc,
    dk.trang_thai AS trang_thai_dk
FROM dang_ky_hoc_phan dk
JOIN sinh_vien sv      ON dk.ma_sv = sv.ma_sv
JOIN lop_hoc_phan lhp  ON dk.ma_lhp = lhp.ma_lhp
JOIN hoc_phan hp       ON lhp.ma_hp = hp.ma_hp
JOIN hoc_ky hk         ON lhp.ma_hk = hk.ma_hk
LEFT JOIN lich_hoc lh  ON lhp.ma_lhp = lh.ma_lhp
WHERE dk.trang_thai = 'DA_DANG_KY'
  AND hk.trang_thai = 'DANG_MO';

-- Truy van 1 (JOIN nhieu bang + STRING_AGG)
SELECT
    lhp.ma_lhp,
    hp.ma_hp,
    hp.ten_hp,
    hp.so_tin_chi,
    k.ten_khoa,
    lhp.giang_vien,
    lhp.si_so_hien_tai || '/' || lhp.si_so_toi_da AS si_so,
    STRING_AGG(
        'Thứ ' || lh.thu_trong_tuan || ' (T' || lh.tiet_bat_dau || '-' || lh.tiet_ket_thuc || ', ' || lh.phong_hoc || ')',
        '; ' ORDER BY lh.thu_trong_tuan, lh.tiet_bat_dau
    ) AS lich_hoc_chi_tiet
FROM lop_hoc_phan lhp
JOIN hoc_phan hp      ON lhp.ma_hp = hp.ma_hp
JOIN khoa k           ON hp.ma_khoa = k.ma_khoa
LEFT JOIN lich_hoc lh ON lhp.ma_lhp = lh.ma_lhp
WHERE lhp.ma_hk = 'HK16'
  AND lhp.trang_thai = 'DANG_MO'
GROUP BY lhp.ma_lhp, hp.ma_hp, hp.ten_hp, hp.so_tin_chi, k.ten_khoa, lhp.giang_vien, lhp.si_so_hien_tai, lhp.si_so_toi_da
ORDER BY lhp.ma_lhp;

-- Truy van 2 (Truy van long NOT EXISTS)
SELECT
    sv.ma_sv,
    sv.ho_ten,
    sv.khoa_hoc,
    k.ten_khoa,
    sv.email
FROM sinh_vien sv
JOIN khoa k ON sv.ma_khoa = k.ma_khoa
WHERE sv.trang_thai = 'DANG_HOC'
  AND NOT EXISTS (
      SELECT 1
      FROM dang_ky_hoc_phan dk
      JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
      WHERE dk.ma_sv = sv.ma_sv
        AND lhp.ma_hk = 'HK16'
        AND dk.trang_thai = 'DA_DANG_KY'
  )
ORDER BY sv.ma_sv;

-- Truy van 3 (GROUP BY / HAVING)
SELECT
    k.ma_khoa,
    k.ten_khoa,
    COUNT(DISTINCT lhp.ma_lhp) AS so_lop_mo,
    SUM(lhp.si_so_hien_tai)    AS tong_luot_dang_ky,
    SUM(lhp.si_so_toi_da)      AS tong_chi_tieu,
    ROUND(SUM(lhp.si_so_hien_tai)::NUMERIC / NULLIF(SUM(lhp.si_so_toi_da), 0) * 100, 2) AS ty_le_dang_ky_pct
FROM khoa k
JOIN hoc_phan hp      ON k.ma_khoa = hp.ma_khoa
JOIN lop_hoc_phan lhp ON hp.ma_hp = lhp.ma_hp
WHERE lhp.ma_hk = 'HK16'
GROUP BY k.ma_khoa, k.ten_khoa
HAVING SUM(lhp.si_so_hien_tai) >= 4
ORDER BY tong_luot_dang_ky DESC;

-- ===================== PHAN 2: THANH VIEN 6 ============================

-- Tac gia: Trương Hồng Ngọc
DROP MATERIALIZED VIEW IF EXISTS mv_thong_ke_dang_ky_lhp;
CREATE MATERIALIZED VIEW mv_thong_ke_dang_ky_lhp AS
SELECT
    lhp.ma_hk,
    k.ma_khoa,
    k.ten_khoa,
    lhp.ma_lhp,
    hp.ma_hp,
    hp.ten_hp,
    lhp.si_so_hien_tai,
    lhp.si_so_toi_da,
    (lhp.si_so_toi_da - lhp.si_so_hien_tai) AS so_cho_con_lai,
    ROUND((lhp.si_so_hien_tai::NUMERIC / lhp.si_so_toi_da) * 100, 2) AS ty_le_lap_day_pct
FROM lop_hoc_phan lhp
JOIN hoc_phan hp ON lhp.ma_hp = hp.ma_hp
JOIN khoa k      ON hp.ma_khoa = k.ma_khoa
WITH DATA;

CREATE UNIQUE INDEX idx_mv_thong_ke_lhp_pk ON mv_thong_ke_dang_ky_lhp(ma_lhp);
-- Luu y: MV la ban chup tai thoi diem tao. Sau khi dang ky/huy, can chay
--   REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke_dang_ky_lhp;
-- (xem ca kiem thu do tre MV trong 07_tests.sql).

-- Truy van 4a (Phep toan tap hop EXCEPT)
SELECT hp.ma_hp, hp.ten_hp
FROM hoc_phan hp
WHERE hp.ma_khoa = 'K01'
EXCEPT
SELECT hp.ma_hp, hp.ten_hp
FROM lop_hoc_phan lhp
JOIN hoc_phan hp ON lhp.ma_hp = hp.ma_hp
WHERE lhp.ma_hk = 'HK16'
ORDER BY ma_hp;

-- Truy van 4b (Phep toan tap hop INTERSECT)
SELECT sv.ma_sv, sv.ho_ten
FROM sinh_vien sv
WHERE sv.ma_sv IN (
    SELECT dk.ma_sv FROM dang_ky_hoc_phan dk WHERE dk.trang_thai = 'DA_DAT'
    INTERSECT
    SELECT dk.ma_sv
    FROM dang_ky_hoc_phan dk
    JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
    WHERE lhp.ma_hk = 'HK16' AND dk.trang_thai = 'DA_DANG_KY'
)
ORDER BY sv.ma_sv;

-- Truy van 5 (CTE + Ham cua so DENSE_RANK)
WITH diem_tich_luy AS (
    SELECT
        sv.ma_sv,
        sv.ho_ten,
        sv.ma_khoa,
        COUNT(*) AS so_mon_dat,
        SUM(hp.so_tin_chi) AS tong_tin_chi,
        ROUND(SUM(dk.diem_tong_ket * hp.so_tin_chi) / SUM(hp.so_tin_chi), 2) AS dtb_tich_luy
    FROM dang_ky_hoc_phan dk
    JOIN sinh_vien sv     ON dk.ma_sv = sv.ma_sv
    JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
    JOIN hoc_phan hp      ON lhp.ma_hp = hp.ma_hp
    WHERE dk.trang_thai = 'DA_DAT' AND dk.diem_tong_ket IS NOT NULL
    GROUP BY sv.ma_sv, sv.ho_ten, sv.ma_khoa
)
SELECT
    k.ten_khoa,
    d.ma_sv,
    d.ho_ten,
    d.so_mon_dat,
    d.tong_tin_chi,
    d.dtb_tich_luy,
    DENSE_RANK() OVER (PARTITION BY d.ma_khoa ORDER BY d.dtb_tich_luy DESC) AS hang_trong_khoa
FROM diem_tich_luy d
JOIN khoa k ON d.ma_khoa = k.ma_khoa
ORDER BY d.ma_khoa, hang_trong_khoa, d.ma_sv;

-- Truy van 6 (Truy van de quy WITH RECURSIVE liet ke chuoi hoc phan hoc truoc - DT04)
WITH RECURSIVE chuoi_hoc_phan_truoc (
    ma_hp_dich, ten_hp_dich, ma_hp_tien_quyet, ten_hp_tien_quyet, cap_do, lo_trinh
) AS (
    SELECT
        hp_dich.ma_hp,
        hp_dich.ten_hp,
        hp_truoc.ma_hp,
        hp_truoc.ten_hp,
        1,
        (hp_truoc.ma_hp || ' -> ' || hp_dich.ma_hp)::TEXT
    FROM hoc_phan_truoc hpt
    JOIN hoc_phan hp_dich  ON hpt.ma_hp = hp_dich.ma_hp
    JOIN hoc_phan hp_truoc ON hpt.ma_hp_truoc = hp_truoc.ma_hp
    WHERE hp_dich.ma_hp IN ('HP005', 'HP013')

    UNION ALL

    SELECT
        cte.ma_hp_dich,
        cte.ten_hp_dich,
        hp_sau.ma_hp,
        hp_sau.ten_hp,
        cte.cap_do + 1,
        (hp_sau.ma_hp || ' -> ' || cte.lo_trinh)::TEXT
    FROM chuoi_hoc_phan_truoc cte
    JOIN hoc_phan_truoc hpt ON cte.ma_hp_tien_quyet = hpt.ma_hp
    JOIN hoc_phan hp_sau    ON hpt.ma_hp_truoc = hp_sau.ma_hp
    WHERE cte.cap_do < 10
)
SELECT DISTINCT *
FROM chuoi_hoc_phan_truoc
ORDER BY ma_hp_dich, cap_do, ma_hp_tien_quyet;
