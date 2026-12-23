-- 06_triggers.sql

-- Tac gia: Tô Thị Mai Linh
CREATE OR REPLACE FUNCTION fn_dieu_chinh_si_so(p_ma_lhp VARCHAR, p_delta INT)
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE v RECORD;
BEGIN
  SELECT si_so_hien_tai AS ht, si_so_toi_da AS td INTO v FROM lop_hoc_phan WHERE ma_lhp=p_ma_lhp FOR UPDATE;
  IF v.ht + p_delta > v.td THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [SI_SO]: Lớp % đã đầy (%/%).', p_ma_lhp, v.ht, v.td USING ERRCODE='U0004';
  END IF;
  UPDATE lop_hoc_phan SET si_so_hien_tai = v.ht + p_delta WHERE ma_lhp=p_ma_lhp;
END $$;

-- Tac gia: Tô Thị Mai Linh
-- Chan ca INSERT, UPDATE va DELETE truc tiep (R4-R10, R13)
CREATE OR REPLACE FUNCTION fn_trg_before_ins_dang_ky()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE v RECORD; v_thieu TEXT;
BEGIN
  -- R10: xoa dang ky con hieu luc cung chi duoc trong han
  IF TG_OP='DELETE' THEN
    IF OLD.trang_thai='DA_DANG_KY' AND NOT EXISTS (SELECT 1 FROM hoc_ky WHERE ma_hk=OLD.ma_hk
                   AND trang_thai='DANG_MO' AND CURRENT_DATE <= han_huy_dang_ky) THEN
      RAISE EXCEPTION 'TRIGGER CHẶN [R10]: Đã quá hạn hủy của học kỳ %.', OLD.ma_hk;
    END IF;
    RETURN OLD;
  END IF;
  -- R10: chuyen sang DA_HUY chi trong han
  IF TG_OP='UPDATE' AND OLD.trang_thai='DA_DANG_KY' AND NEW.trang_thai='DA_HUY' THEN
    IF NOT EXISTS (SELECT 1 FROM hoc_ky WHERE ma_hk=OLD.ma_hk AND trang_thai='DANG_MO'
                   AND CURRENT_DATE <= han_huy_dang_ky) THEN
      RAISE EXCEPTION 'TRIGGER CHẶN [R10]: Đã quá hạn hủy của học kỳ %.', OLD.ma_hk;
    END IF;
    RETURN NEW;
  END IF;
  IF NEW.trang_thai <> 'DA_DANG_KY' THEN RETURN NEW; END IF;
  -- Cap nhat khong doi noi dung dang ky thi bo qua
  IF TG_OP='UPDATE' AND (NEW.mssv, NEW.ma_lhp, NEW.ma_mh, NEW.ma_hk, NEW.trang_thai)
       IS NOT DISTINCT FROM (OLD.mssv, OLD.ma_lhp, OLD.ma_mh, OLD.ma_hk, OLD.trang_thai) THEN
    RETURN NEW;
  END IF;

  PERFORM pg_advisory_xact_lock(hashtext('dk_sv:'||NEW.mssv));
  IF NOT EXISTS (SELECT 1 FROM sinh_vien WHERE mssv=NEW.mssv AND trang_thai='Đang học') THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R4]: Sinh viên % không đang học.', NEW.mssv USING ERRCODE='U0001';
  END IF;
  SELECT l.trang_thai AS tt_lop, l.si_so_hien_tai AS ht, l.si_so_toi_da AS td, h.trang_thai AS tt_hk, m.so_tin_chi AS tc
    INTO v FROM lop_hoc_phan l JOIN hoc_ky h USING (ma_hk) JOIN mon_hoc m USING (ma_mh)
   WHERE l.ma_lhp=NEW.ma_lhp FOR UPDATE OF l;
  IF v.tt_lop IS DISTINCT FROM 'DANG_MO' OR v.tt_hk IS DISTINCT FROM 'DANG_MO' THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R5]: Lớp % hoặc học kỳ không mở.', NEW.ma_lhp USING ERRCODE='U0001';
  END IF;
  IF EXISTS (SELECT 1 FROM dang_ky_hoc d LEFT JOIN diem di USING (ma_dk)
             WHERE d.mssv=NEW.mssv AND d.ma_mh=NEW.ma_mh AND d.ma_dk<>NEW.ma_dk AND d.trang_thai='DA_DANG_KY'
               AND (d.ma_hk=NEW.ma_hk OR di.diem_tk>=5)) THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R6]: Sinh viên % đã đạt hoặc đã đăng ký môn %.', NEW.mssv, NEW.ma_mh USING ERRCODE='U0001';
  END IF;
  SELECT string_agg(t.ma_mh_truoc, ', ') INTO v_thieu FROM hoc_phan_truoc t
   WHERE t.ma_mh=NEW.ma_mh AND t.bat_buoc_dat
     AND NOT EXISTS (SELECT 1 FROM dang_ky_hoc d JOIN diem di USING (ma_dk)
                     WHERE d.mssv=NEW.mssv AND d.ma_mh=t.ma_mh_truoc AND di.diem_tk>=5);
  IF v_thieu IS NOT NULL THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R7]: Sinh viên % chưa đạt: %.', NEW.mssv, v_thieu USING ERRCODE='U0002';
  END IF;
  IF fn_kiem_tra_trung_lich(NEW.mssv, NEW.ma_lhp, NEW.ma_dk) THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R8]: Lớp % trùng lịch.', NEW.ma_lhp USING ERRCODE='U0003';
  END IF;
  IF (TG_OP='INSERT' OR NEW.ma_lhp<>OLD.ma_lhp OR OLD.trang_thai='DA_HUY') AND v.ht >= v.td THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R9]: Lớp % đã đầy (%/%).', NEW.ma_lhp, v.ht, v.td USING ERRCODE='U0004';
  END IF;
  IF fn_tinh_tong_tin_chi_hk(NEW.mssv, NEW.ma_hk, NEW.ma_dk) + v.tc > 25 THEN
    RAISE EXCEPTION 'TRIGGER CHẶN [R13]: Sinh viên % vượt 25 tín chỉ.', NEW.mssv USING ERRCODE='U0005';
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_before_ins_dang_ky ON dang_ky_hoc;
-- Tac gia: Tô Thị Mai Linh
CREATE TRIGGER trg_before_ins_dang_ky
BEFORE INSERT OR UPDATE OF mssv, ma_mh, ma_hk, ma_lhp, trang_thai OR DELETE ON dang_ky_hoc
FOR EACH ROW EXECUTE FUNCTION fn_trg_before_ins_dang_ky();

-- Tac gia: Tô Thị Mai Linh  (R11)
CREATE OR REPLACE FUNCTION fn_trg_after_iud_dang_ky()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP='UPDATE' AND NEW.ma_lhp=OLD.ma_lhp AND NEW.trang_thai=OLD.trang_thai THEN RETURN NEW; END IF;
  IF TG_OP IN ('UPDATE','DELETE') THEN
    IF OLD.trang_thai='DA_DANG_KY' THEN PERFORM fn_dieu_chinh_si_so(OLD.ma_lhp,-1); END IF;
  END IF;
  IF TG_OP IN ('INSERT','UPDATE') THEN
    IF NEW.trang_thai='DA_DANG_KY' THEN PERFORM fn_dieu_chinh_si_so(NEW.ma_lhp,+1); END IF;
  END IF;
  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS trg_after_ins_upd_del_dang_ky ON dang_ky_hoc;
-- Tac gia: Tô Thị Mai Linh
CREATE TRIGGER trg_after_ins_upd_del_dang_ky
AFTER INSERT OR UPDATE OF trang_thai, ma_lhp OR DELETE ON dang_ky_hoc
FOR EACH ROW EXECUTE FUNCTION fn_trg_after_iud_dang_ky();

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
