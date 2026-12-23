-- 05_functions.sql

-- Tac gia: Trần Xuân Nhật Hào
CREATE OR REPLACE FUNCTION fn_tinh_tong_tin_chi_hk(p_mssv VARCHAR, p_ma_hk VARCHAR, p_bo_qua_ma_dk INT DEFAULT 0)
RETURNS INT LANGUAGE plpgsql STABLE AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM sinh_vien WHERE mssv=p_mssv) THEN
    RAISE EXCEPTION 'LỖI HÀM [SV_KHONG_TON_TAI]: %', p_mssv;
  END IF;
  RETURN (SELECT coalesce(sum(m.so_tin_chi),0) FROM dang_ky_hoc d JOIN mon_hoc m USING (ma_mh)
          WHERE d.mssv=p_mssv AND d.ma_hk=p_ma_hk AND d.trang_thai='DA_DANG_KY' AND d.ma_dk<>p_bo_qua_ma_dk);
END $$;

-- Tac gia: Thái Nguyên An
CREATE OR REPLACE FUNCTION fn_kiem_tra_giao_tiet(bd1 INT, kt1 INT, bd2 INT, kt2 INT)
RETURNS BOOLEAN LANGUAGE sql IMMUTABLE STRICT
AS $$ SELECT greatest(bd1,bd2) <= least(kt1,kt2) $$;

-- Tac gia: Phan Thanh Trúc
CREATE OR REPLACE FUNCTION fn_kiem_tra_trung_lich(p_mssv VARCHAR, p_ma_lhp VARCHAR, p_bo_qua_ma_dk INT DEFAULT 0)
RETURNS BOOLEAN LANGUAGE plpgsql STABLE AS $$
DECLARE v_ma_hk VARCHAR;
BEGIN
  SELECT ma_hk INTO v_ma_hk FROM lop_hoc_phan WHERE ma_lhp=p_ma_lhp;
  IF NOT FOUND THEN RAISE EXCEPTION 'LỖI HÀM [LHP_KHONG_TON_TAI]: %', p_ma_lhp; END IF;
  RETURN EXISTS (
    SELECT 1 FROM lich_hoc moi
    JOIN dang_ky_hoc d ON d.mssv=p_mssv AND d.ma_hk=v_ma_hk AND d.trang_thai='DA_DANG_KY'
                      AND d.ma_lhp<>p_ma_lhp AND d.ma_dk<>p_bo_qua_ma_dk
    JOIN lich_hoc cu ON cu.ma_lhp=d.ma_lhp AND cu.thu_trong_tuan=moi.thu_trong_tuan
    WHERE moi.ma_lhp=p_ma_lhp
      AND fn_kiem_tra_giao_tiet(moi.tiet_bat_dau, moi.tiet_ket_thuc, cu.tiet_bat_dau, cu.tiet_ket_thuc));
END $$;

-- Tac gia: Phan Thanh Trúc
CREATE OR REPLACE FUNCTION fn_goi_y_lop_hoc_phan(p_mssv VARCHAR, p_ma_hk VARCHAR)
RETURNS TABLE (ma_lhp VARCHAR, ma_mh VARCHAR, ten_mh VARCHAR, so_tin_chi INT, so_cho_con_lai INT)
LANGUAGE plpgsql STABLE AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM sinh_vien s WHERE s.mssv=p_mssv AND s.trang_thai='Đang học') THEN
    RAISE EXCEPTION 'LỖI HÀM [SV_KHONG_HOP_LE]: %', p_mssv;
  END IF;
  RETURN QUERY
  SELECT l.ma_lhp, m.ma_mh, m.ten_mh, m.so_tin_chi, l.si_so_toi_da - l.si_so_hien_tai
  FROM lop_hoc_phan l JOIN mon_hoc m ON m.ma_mh=l.ma_mh JOIN hoc_ky h ON h.ma_hk=l.ma_hk
  WHERE l.ma_hk=p_ma_hk AND l.trang_thai='DANG_MO' AND h.trang_thai='DANG_MO'
    AND l.si_so_hien_tai < l.si_so_toi_da
    AND NOT EXISTS (SELECT 1 FROM dang_ky_hoc d LEFT JOIN diem di ON di.ma_dk=d.ma_dk
                    WHERE d.mssv=p_mssv AND d.ma_mh=l.ma_mh AND d.trang_thai='DA_DANG_KY'
                      AND (d.ma_hk=p_ma_hk OR di.diem_tk>=5))
    AND NOT EXISTS (SELECT 1 FROM hoc_phan_truoc t WHERE t.ma_mh=l.ma_mh AND t.bat_buoc_dat
                    AND NOT EXISTS (SELECT 1 FROM dang_ky_hoc d JOIN diem di ON di.ma_dk=d.ma_dk
                        WHERE d.mssv=p_mssv AND d.ma_mh=t.ma_mh_truoc AND di.diem_tk>=5))
    AND NOT fn_kiem_tra_trung_lich(p_mssv, l.ma_lhp)
    AND fn_tinh_tong_tin_chi_hk(p_mssv, p_ma_hk) + m.so_tin_chi <= 25
  ORDER BY l.ma_lhp;
END $$;
