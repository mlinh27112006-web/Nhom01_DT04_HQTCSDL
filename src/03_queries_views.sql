-- 03_queries_views.sql
-- Tac gia: Tô Thị Mai Linh
CREATE OR REPLACE VIEW vw_thoi_khoa_bieu_sv AS
SELECT d.mssv, sv.ho_ten, sv.ma_lop, d.ma_hk, d.ma_lhp, m.ma_mh, m.ten_mh, m.so_tin_chi,
       gv.ho_ten AS giang_vien, lh.thu_trong_tuan, lh.tiet_bat_dau, lh.tiet_ket_thuc, lh.phong_hoc
FROM dang_ky_hoc d
JOIN sinh_vien sv ON sv.mssv = d.mssv
JOIN mon_hoc m    ON m.ma_mh = d.ma_mh
JOIN hoc_ky hk    ON hk.ma_hk = d.ma_hk
JOIN lop_hoc_phan l ON l.ma_lhp = d.ma_lhp
LEFT JOIN giang_vien gv ON gv.ma_gv = l.ma_gv
LEFT JOIN lich_hoc lh   ON lh.ma_lhp = d.ma_lhp
WHERE d.trang_thai = 'DA_DANG_KY' AND hk.trang_thai = 'DANG_MO';

-- Q1: JOIN nhieu bang + STRING_AGG
SELECT l.ma_lhp, m.ten_mh, k.ten_khoa, gv.ho_ten AS giang_vien, l.si_so_hien_tai||'/'||l.si_so_toi_da AS si_so,
       string_agg('Thứ '||lh.thu_trong_tuan||' (T'||lh.tiet_bat_dau||'-'||lh.tiet_ket_thuc||')', '; '
                  ORDER BY lh.thu_trong_tuan) AS lich
FROM lop_hoc_phan l
JOIN mon_hoc m USING (ma_mh)
JOIN giang_vien gv ON gv.ma_gv = l.ma_gv
JOIN khoa k ON k.ma_khoa = gv.ma_khoa
LEFT JOIN lich_hoc lh USING (ma_lhp)
WHERE l.ma_hk = '2026-1'
GROUP BY l.ma_lhp, m.ten_mh, k.ten_khoa, gv.ho_ten ORDER BY l.ma_lhp;

-- Q2: truy van long NOT EXISTS
SELECT sv.mssv, sv.ho_ten, lp.ten_lop, n.ten_nganh
FROM sinh_vien sv JOIN lop lp USING (ma_lop) JOIN nganh n USING (ma_nganh)
WHERE sv.trang_thai = 'Đang học'
  AND NOT EXISTS (SELECT 1 FROM dang_ky_hoc d WHERE d.mssv = sv.mssv AND d.ma_hk = '2026-1'
                  AND d.trang_thai = 'DA_DANG_KY')
ORDER BY sv.mssv;

-- Q3: GROUP BY / HAVING
SELECT k.ma_khoa, k.ten_khoa, count(*) AS so_luot_dang_ky, count(DISTINCT d.mssv) AS so_sinh_vien
FROM dang_ky_hoc d JOIN sinh_vien sv USING (mssv) JOIN lop USING (ma_lop)
JOIN nganh USING (ma_nganh) JOIN khoa k USING (ma_khoa)
WHERE d.ma_hk = '2026-1' AND d.trang_thai = 'DA_DANG_KY'
GROUP BY k.ma_khoa, k.ten_khoa HAVING count(*) >= 1 ORDER BY so_luot_dang_ky DESC;

-- Tac gia: Trương Hồng Ngọc
DROP MATERIALIZED VIEW IF EXISTS mv_thong_ke_dang_ky_lhp;
CREATE MATERIALIZED VIEW mv_thong_ke_dang_ky_lhp AS
SELECT l.ma_hk, l.ma_lhp, m.ma_mh, m.ten_mh, l.si_so_hien_tai, l.si_so_toi_da,
       l.si_so_toi_da - l.si_so_hien_tai AS so_cho_con_lai,
       round(l.si_so_hien_tai * 100.0 / l.si_so_toi_da, 2) AS ty_le_lap_day_pct
FROM lop_hoc_phan l JOIN mon_hoc m USING (ma_mh);
CREATE UNIQUE INDEX idx_mv_thong_ke_lhp ON mv_thong_ke_dang_ky_lhp(ma_lhp);

-- Q4a: EXCEPT - mon co hoc phan hoc truoc nhung chua mo lop o 2026-1
SELECT ma_mh FROM hoc_phan_truoc EXCEPT SELECT ma_mh FROM lop_hoc_phan WHERE ma_hk='2026-1' ORDER BY ma_mh;
-- Q4b: INTERSECT - sinh vien vua co mon da dat, vua dang hoc ky nay
SELECT mssv FROM dang_ky_hoc JOIN diem USING (ma_dk) WHERE diem_tk >= 5
INTERSECT
SELECT mssv FROM dang_ky_hoc WHERE ma_hk='2026-1' AND trang_thai='DA_DANG_KY'
ORDER BY mssv;
-- Q5: CTE + DENSE_RANK - diem tich luy, xep hang trong lop
WITH tl AS (
  SELECT sv.ma_lop, sv.mssv, sv.ho_ten, sum(m.so_tin_chi) AS tin_chi,
         round(sum(di.diem_tk*m.so_tin_chi)/sum(m.so_tin_chi), 2) AS dtb
  FROM dang_ky_hoc d JOIN diem di USING (ma_dk) JOIN mon_hoc m USING (ma_mh) JOIN sinh_vien sv USING (mssv)
  WHERE di.diem_tk >= 5 GROUP BY sv.ma_lop, sv.mssv, sv.ho_ten)
SELECT *, dense_rank() OVER (PARTITION BY ma_lop ORDER BY dtb DESC) AS hang FROM tl ORDER BY ma_lop, hang, mssv;
-- Q6: WITH RECURSIVE - chuoi hoc phan hoc truoc (trong tam DT04)
WITH RECURSIVE chuoi(ma_dich, ma_truoc, bat_buoc, cap_do, lo_trinh) AS (
  SELECT ma_mh, ma_mh_truoc, bat_buoc_dat, 1, (ma_mh_truoc||' -> '||ma_mh)::text
  FROM hoc_phan_truoc WHERE ma_mh IN ('IT3001','IT4001')
  UNION ALL
  SELECT c.ma_dich, h.ma_mh_truoc, h.bat_buoc_dat, c.cap_do+1, h.ma_mh_truoc||' -> '||c.lo_trinh
  FROM chuoi c JOIN hoc_phan_truoc h ON h.ma_mh = c.ma_truoc
  WHERE c.cap_do < 10)
SELECT c.*, m.ten_mh AS ten_mon_truoc FROM chuoi c JOIN mon_hoc m ON m.ma_mh = c.ma_truoc
ORDER BY ma_dich, cap_do, ma_truoc;
