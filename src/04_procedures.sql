-- 04_procedures.sql

-- Tac gia: Võ Thị Thanh Ngân
CREATE OR REPLACE PROCEDURE sp_dang_ky_hoc_phan(
  IN p_mssv VARCHAR, IN p_ma_lhp VARCHAR, OUT p_ma_dk INT, OUT p_thong_bao TEXT,
  IN p_ghi_chu VARCHAR DEFAULT 'Đăng ký trực tuyến')
LANGUAGE plpgsql AS $$
DECLARE
  v_sv_tt TEXT; v_lop RECORD; v_thieu TEXT; v_tc INT; v_si_so RECORD;
  c_tin_chi_toi_da CONSTANT INT := 25;   -- R13
BEGIN
  -- Buoc 0: cac yeu cau cua cung mot sinh vien chay lan luot
  PERFORM pg_advisory_xact_lock(hashtext('dk_sv:'||coalesce(p_mssv,'')));

  -- Buoc 1: sinh vien, lop, hoc ky, trung mon, tin chi (R4, R5, R6, R13)
  SELECT trang_thai INTO v_sv_tt FROM sinh_vien WHERE mssv = p_mssv;
  IF v_sv_tt IS DISTINCT FROM 'Đang học' THEN
    RAISE EXCEPTION 'LỖI BƯỚC 1 [SV_KHONG_HOP_LE]: Sinh viên % không tồn tại hoặc không đang học.', p_mssv USING ERRCODE='U0001';
  END IF;
  SELECT l.ma_mh, l.ma_hk, l.trang_thai AS tt_lop, h.trang_thai AS tt_hk, m.so_tin_chi INTO v_lop
    FROM lop_hoc_phan l JOIN hoc_ky h USING (ma_hk) JOIN mon_hoc m USING (ma_mh) WHERE l.ma_lhp = p_ma_lhp;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'LỖI BƯỚC 1 [LHP_KHONG_TON_TAI]: Lớp % không tồn tại.', p_ma_lhp USING ERRCODE='U0001';
  END IF;
  IF v_lop.tt_lop <> 'DANG_MO' OR v_lop.tt_hk <> 'DANG_MO' THEN
    RAISE EXCEPTION 'LỖI BƯỚC 1 [LOP_HOAC_HK_DONG]: Lớp % hoặc học kỳ % không mở.', p_ma_lhp, v_lop.ma_hk USING ERRCODE='U0001';
  END IF;
  IF EXISTS (SELECT 1 FROM dang_ky_hoc d JOIN diem di USING (ma_dk)
             WHERE d.mssv=p_mssv AND d.ma_mh=v_lop.ma_mh AND di.diem_tk >= 5) THEN
    RAISE EXCEPTION 'LỖI BƯỚC 1 [DA_DAT_MON]: Sinh viên % đã đạt môn %.', p_mssv, v_lop.ma_mh USING ERRCODE='U0001';
  END IF;
  IF EXISTS (SELECT 1 FROM dang_ky_hoc WHERE mssv=p_mssv AND ma_mh=v_lop.ma_mh AND ma_hk=v_lop.ma_hk
             AND trang_thai='DA_DANG_KY') THEN
    RAISE EXCEPTION 'LỖI BƯỚC 1 [DA_DANG_KY_MON]: Sinh viên % đã đăng ký môn % trong học kỳ %.', p_mssv, v_lop.ma_mh, v_lop.ma_hk USING ERRCODE='U0001';
  END IF;
  v_tc := fn_tinh_tong_tin_chi_hk(p_mssv, v_lop.ma_hk) + v_lop.so_tin_chi;
  IF v_tc > c_tin_chi_toi_da THEN
    RAISE EXCEPTION 'LỖI BƯỚC 1 [VUOT_TIN_CHI]: Sinh viên % sẽ có % tín chỉ (tối đa %).', p_mssv, v_tc, c_tin_chi_toi_da USING ERRCODE='U0005';
  END IF;

  -- Buoc 2: hoc phan hoc truoc (R7)
  SELECT string_agg(h.ma_mh_truoc, ', ' ORDER BY h.ma_mh_truoc) INTO v_thieu
  FROM hoc_phan_truoc h
  WHERE h.ma_mh = v_lop.ma_mh AND h.bat_buoc_dat
    AND NOT EXISTS (SELECT 1 FROM dang_ky_hoc d JOIN diem di USING (ma_dk)
                    WHERE d.mssv=p_mssv AND d.ma_mh=h.ma_mh_truoc AND di.diem_tk >= 5);
  IF v_thieu IS NOT NULL THEN
    RAISE EXCEPTION 'LỖI BƯỚC 2 [THIEU_HOC_PHAN_TRUOC]: Sinh viên % chưa đạt: %.', p_mssv, v_thieu USING ERRCODE='U0002';
  END IF;

  -- Buoc 3: trung lich (R8)
  IF fn_kiem_tra_trung_lich(p_mssv, p_ma_lhp) THEN
    RAISE EXCEPTION 'LỖI BƯỚC 3 [TRUNG_LICH_HOC]: Lớp % trùng lịch với lớp đã đăng ký.', p_ma_lhp USING ERRCODE='U0003';
  END IF;

  -- Buoc 4: khoa dong lop va kiem tra si so (R9)
  SELECT si_so_hien_tai, si_so_toi_da INTO v_si_so FROM lop_hoc_phan WHERE ma_lhp=p_ma_lhp FOR UPDATE;
  IF v_si_so.si_so_hien_tai >= v_si_so.si_so_toi_da THEN
    RAISE EXCEPTION 'LỖI BƯỚC 4 [HET_SI_SO]: Lớp % đã đủ sĩ số (%/%).', p_ma_lhp, v_si_so.si_so_hien_tai, v_si_so.si_so_toi_da USING ERRCODE='U0004';
  END IF;

  -- Tung huy lop nay thi khoi phuc ban ghi cu
  UPDATE dang_ky_hoc SET trang_thai='DA_DANG_KY', thoi_gian_dk=now(), ghi_chu=p_ghi_chu
   WHERE mssv=p_mssv AND ma_lhp=p_ma_lhp AND trang_thai='DA_HUY' RETURNING ma_dk INTO p_ma_dk;
  IF NOT FOUND THEN
    INSERT INTO dang_ky_hoc (mssv, ma_mh, ma_hk, ma_lhp, ghi_chu)
    VALUES (p_mssv, v_lop.ma_mh, v_lop.ma_hk, p_ma_lhp, p_ghi_chu) RETURNING ma_dk INTO p_ma_dk;
  END IF;
  p_thong_bao := format('Đăng ký thành công lớp %s cho sinh viên %s.', p_ma_lhp, p_mssv);
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'LỖI RÀNG BUỘC [TRUNG_KHOA]: Sinh viên % đã có đăng ký lớp %.', p_mssv, p_ma_lhp USING ERRCODE='unique_violation';
END $$;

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
