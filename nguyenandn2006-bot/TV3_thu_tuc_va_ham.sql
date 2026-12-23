-- Trich tu src/ ban moi. Tac gia: Thái Nguyên An
-- Tac gia: Thái Nguyên An
CREATE OR REPLACE PROCEDURE sp_mo_lop_hoc_phan_hang_loat(
  IN p_ma_hk VARCHAR, IN p_ds_ma_mh VARCHAR[], IN p_ma_gv VARCHAR DEFAULT NULL,
  IN p_si_so_toi_da INT DEFAULT 60, INOUT p_so_lop INT DEFAULT 0)
LANGUAGE plpgsql AS $$
DECLARE v_mh VARCHAR; v_stt INT; v_nhom INT;
BEGIN
  p_so_lop := 0;
  IF coalesce(cardinality(p_ds_ma_mh),0) = 0 THEN
    RAISE EXCEPTION 'LỖI MỞ LỚP [DANH_SACH_RONG]';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM hoc_ky WHERE ma_hk=p_ma_hk AND trang_thai<>'DA_KET_THUC') THEN
    RAISE EXCEPTION 'LỖI MỞ LỚP [HOC_KY_KHONG_HOP_LE]: %', p_ma_hk;
  END IF;
  PERFORM pg_advisory_xact_lock(hashtext('mo_lop'));
  SELECT coalesce(max(substring(ma_lhp FROM '^LHP([0-9]+)$')::int),0) INTO v_stt FROM lop_hoc_phan;
  FOREACH v_mh IN ARRAY p_ds_ma_mh LOOP
    IF NOT EXISTS (SELECT 1 FROM mon_hoc WHERE ma_mh=v_mh) THEN
      RAISE EXCEPTION 'LỖI MỞ LỚP [MON_KHONG_TON_TAI]: %', v_mh;
    END IF;
    SELECT coalesce(max(substring(ten_nhom FROM '^N([0-9]+)$')::int),0)+1 INTO v_nhom
      FROM lop_hoc_phan WHERE ma_mh=v_mh AND ma_hk=p_ma_hk;
    v_stt := v_stt + 1;
    INSERT INTO lop_hoc_phan (ma_lhp, ma_mh, ma_hk, ten_nhom, ma_gv, si_so_toi_da)
    SELECT 'LHP'||v_stt, v_mh, p_ma_hk, 'N'||lpad(v_nhom::text,2,'0'), coalesce(p_ma_gv, ma_gv), p_si_so_toi_da
      FROM mon_hoc WHERE ma_mh=v_mh;
    p_so_lop := p_so_lop + 1;
  END LOOP;
END $$;

-- Tac gia: Thái Nguyên An
CREATE OR REPLACE FUNCTION fn_kiem_tra_giao_tiet(bd1 INT, kt1 INT, bd2 INT, kt2 INT)
RETURNS BOOLEAN LANGUAGE sql IMMUTABLE STRICT
AS $$ SELECT greatest(bd1,bd2) <= least(kt1,kt2) $$;

