-- Trich tu src/ ban moi. Tac gia: Trương Hồng Ngọc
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

-- Tac gia: Trương Hồng Ngọc  (R12)
CREATE OR REPLACE FUNCTION fn_trg_before_upd_lop_hp()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.si_so_toi_da < OLD.si_so_toi_da AND NEW.si_so_toi_da < NEW.si_so_hien_tai THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R12]: Không thể giảm sĩ số tối đa xuống % khi đã có % SV.', NEW.si_so_toi_da, NEW.si_so_hien_tai;
  END IF;
  IF OLD.si_so_hien_tai > 0 AND (NEW.ma_mh<>OLD.ma_mh OR NEW.ma_hk<>OLD.ma_hk) THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R12]: Lớp % đã có SV, cấm đổi môn/học kỳ.', OLD.ma_lhp;
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_before_upd_lop_hp ON lop_hoc_phan;
-- Tac gia: Trương Hồng Ngọc
CREATE TRIGGER trg_before_upd_lop_hp BEFORE UPDATE ON lop_hoc_phan
FOR EACH ROW EXECUTE FUNCTION fn_trg_before_upd_lop_hp();
