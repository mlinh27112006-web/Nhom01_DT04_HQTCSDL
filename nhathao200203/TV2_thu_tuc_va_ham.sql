-- Trich tu src/ ban moi. Tac gia: Trần Xuân Nhật Hào
-- Tac gia: Trần Xuân Nhật Hào
CREATE OR REPLACE PROCEDURE sp_huy_dang_ky_hoc_phan(
  IN p_mssv VARCHAR, IN p_ma_lhp VARCHAR, OUT p_thong_bao TEXT,
  IN p_ly_do VARCHAR DEFAULT 'Sinh viên hủy trong thời hạn')
LANGUAGE plpgsql AS $$
DECLARE v RECORD;
BEGIN
  SELECT d.ma_dk, h.ma_hk, h.han_huy_dang_ky, h.trang_thai INTO v
    FROM dang_ky_hoc d JOIN hoc_ky h USING (ma_hk)
   WHERE d.mssv=p_mssv AND d.ma_lhp=p_ma_lhp AND d.trang_thai='DA_DANG_KY'
     FOR UPDATE OF d;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'LỖI HỦY [KHONG_TIM_THAY]: Sinh viên % không có đăng ký hiệu lực ở lớp %.', p_mssv, p_ma_lhp;
  END IF;
  IF v.trang_thai <> 'DANG_MO' OR CURRENT_DATE > v.han_huy_dang_ky THEN
    RAISE EXCEPTION 'LỖI HỦY [QUA_HAN_HUY]: Đã quá hạn hủy (%) của học kỳ %.', v.han_huy_dang_ky, v.ma_hk;
  END IF;
  UPDATE dang_ky_hoc SET trang_thai='DA_HUY', ghi_chu=p_ly_do WHERE ma_dk=v.ma_dk;
  p_thong_bao := format('Đã hủy đăng ký lớp %s của sinh viên %s.', p_ma_lhp, p_mssv);
END $$;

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

