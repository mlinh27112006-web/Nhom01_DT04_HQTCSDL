-- =====================================================================
-- PHAN VIEW, TRUY VAN Q1-Q3 & TRIGGER CUA THANH VIEN 5: TO THI MAI LINH
-- Dong gop vao tep: src/03_queries_views.sql & src/06_triggers.sql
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


-- ---------------------------------------------------------------------
-- HAM PHU TRO: cong/tru si so co kiem tra ro rang (dung boi trigger 2)
-- ---------------------------------------------------------------------
-- Tac gia: Tô Thị Mai Linh
CREATE OR REPLACE FUNCTION fn_dieu_chinh_si_so(p_ma_lhp VARCHAR, p_delta INT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_ht INT; v_td INT;
BEGIN
    SELECT si_so_hien_tai, si_so_toi_da INTO v_ht, v_td
    FROM lop_hoc_phan WHERE ma_lhp = p_ma_lhp FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'TRIGGER CHẶN [SI_SO]: Lớp học phần "%" không tồn tại.', p_ma_lhp;
    END IF;
    IF v_ht + p_delta > v_td THEN
        RAISE EXCEPTION 'TRIGGER CHẶN [SI_SO]: Lớp "%" đã đầy (% / %), không thể thêm đăng ký.',
            p_ma_lhp, v_ht, v_td USING ERRCODE = 'U0004';
    END IF;
    UPDATE lop_hoc_phan SET si_so_hien_tai = GREATEST(v_ht + p_delta, 0) WHERE ma_lhp = p_ma_lhp;
END;
$$;

-- ---------------------------------------------------------------------
-- TRIGGER 1 (BEFORE INSERT trên dang_ky_hoc_phan) - R4, R5, R6, R7, R8, R9
-- Chặn cả khi INSERT trực tiếp, không đi qua thủ tục.
-- ---------------------------------------------------------------------
-- Tac gia: Tô Thị Mai Linh
CREATE OR REPLACE FUNCTION fn_trg_before_ins_dang_ky()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_sv_tt      VARCHAR(20);
    v_lhp_tt     VARCHAR(20);
    v_si_so_ht   INT;
    v_si_so_td   INT;
    v_ma_hp      VARCHAR(12);
    v_ma_hk      VARCHAR(10);
    v_thieu_tq   TEXT;
BEGIN
    IF NEW.trang_thai = 'DA_DANG_KY' THEN
        -- Tuan tu hoa theo sinh vien (cung khoa voi sp_dang_ky_hoc_phan)
        PERFORM pg_advisory_xact_lock(hashtext('dk_sv:' || NEW.ma_sv));

        SELECT trang_thai INTO v_sv_tt FROM sinh_vien WHERE ma_sv = NEW.ma_sv;
        IF v_sv_tt IS NULL OR v_sv_tt <> 'DANG_HOC' THEN
            RAISE EXCEPTION 'TRIGGER CHẶN [BEFORE INSERT]: Sinh viên "%" không ở trạng thái DANG_HOC (hiện tại: %).',
                NEW.ma_sv, COALESCE(v_sv_tt, 'KHÔNG TỒN TẠI');
        END IF;

        SELECT lhp.trang_thai, lhp.si_so_hien_tai, lhp.si_so_toi_da, lhp.ma_hp, lhp.ma_hk
        INTO v_lhp_tt, v_si_so_ht, v_si_so_td, v_ma_hp, v_ma_hk
        FROM lop_hoc_phan lhp
        WHERE lhp.ma_lhp = NEW.ma_lhp
        FOR UPDATE;

        IF v_lhp_tt IS NULL OR v_lhp_tt <> 'DANG_MO' THEN
            RAISE EXCEPTION 'TRIGGER CHẶN [BEFORE INSERT]: Lớp học phần "%" không ở trạng thái DANG_MO (hiện tại: %).',
                NEW.ma_lhp, COALESCE(v_lhp_tt, 'KHÔNG TỒN TẠI');
        END IF;

        IF v_si_so_ht >= v_si_so_td THEN
            RAISE EXCEPTION 'TRIGGER CHẶN [BEFORE INSERT]: Lớp học phần "%" đã đầy sĩ số (%/%).',
                NEW.ma_lhp, v_si_so_ht, v_si_so_td;
        END IF;

        -- R6: da dat mon, hoac da dang ky nhom khac cua cung hoc phan trong hoc ky
        IF EXISTS (
            SELECT 1 FROM dang_ky_hoc_phan dk
            JOIN lop_hoc_phan l ON l.ma_lhp = dk.ma_lhp
            WHERE dk.ma_sv = NEW.ma_sv AND l.ma_hp = v_ma_hp
              AND ( dk.trang_thai = 'DA_DAT'
                    OR (dk.trang_thai = 'DA_DANG_KY' AND l.ma_hk = v_ma_hk) )
        ) THEN
            RAISE EXCEPTION 'TRIGGER CHẶN [BEFORE INSERT]: Sinh viên "%" đã đạt hoặc đã đăng ký học phần "%" (R6).',
                NEW.ma_sv, v_ma_hp;
        END IF;

        -- R7: hoc phan hoc truoc bat buoc
        SELECT STRING_AGG(hpt.ma_hp_truoc, ', ' ORDER BY hpt.ma_hp_truoc) INTO v_thieu_tq
        FROM hoc_phan_truoc hpt
        WHERE hpt.ma_hp = v_ma_hp AND hpt.bat_buoc_dat
          AND NOT EXISTS (
              SELECT 1 FROM dang_ky_hoc_phan dk JOIN lop_hoc_phan l ON l.ma_lhp = dk.ma_lhp
              WHERE dk.ma_sv = NEW.ma_sv AND l.ma_hp = hpt.ma_hp_truoc AND dk.trang_thai = 'DA_DAT');
        IF v_thieu_tq IS NOT NULL THEN
            RAISE EXCEPTION 'TRIGGER CHẶN [BEFORE INSERT]: Sinh viên "%" chưa đạt học phần học trước: % (R7).',
                NEW.ma_sv, v_thieu_tq USING ERRCODE = 'U0002';
        END IF;

        -- R8: trung lich (dung ham CLO3)
        IF fn_kiem_tra_trung_lich(NEW.ma_sv, NEW.ma_lhp) THEN
            RAISE EXCEPTION 'TRIGGER CHẶN [BEFORE INSERT]: Lớp "%" trùng lịch với lớp sinh viên "%" đã đăng ký (R8).',
                NEW.ma_lhp, NEW.ma_sv USING ERRCODE = 'U0003';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_before_ins_dang_ky ON dang_ky_hoc_phan;
-- Tac gia: Tô Thị Mai Linh
CREATE TRIGGER trg_before_ins_dang_ky
BEFORE INSERT ON dang_ky_hoc_phan
FOR EACH ROW
EXECUTE FUNCTION fn_trg_before_ins_dang_ky();

-- ---------------------------------------------------------------------
-- TRIGGER 2 (AFTER INSERT OR UPDATE OF trang_thai, ma_lhp OR DELETE) - R11
-- ---------------------------------------------------------------------
-- Tac gia: Tô Thị Mai Linh
CREATE OR REPLACE FUNCTION fn_trg_after_iud_dang_ky()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.trang_thai <> 'DA_HUY' THEN
            PERFORM fn_dieu_chinh_si_so(NEW.ma_lhp, +1);
        END IF;
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.ma_lhp IS DISTINCT FROM OLD.ma_lhp THEN
            -- Doi lop: tru lop cu, cong lop moi (truong hop truoc day bi bo sot)
            IF OLD.trang_thai <> 'DA_HUY' THEN
                PERFORM fn_dieu_chinh_si_so(OLD.ma_lhp, -1);
            END IF;
            IF NEW.trang_thai <> 'DA_HUY' THEN
                PERFORM fn_dieu_chinh_si_so(NEW.ma_lhp, +1);
            END IF;
        ELSIF OLD.trang_thai <> 'DA_HUY' AND NEW.trang_thai = 'DA_HUY' THEN
            PERFORM fn_dieu_chinh_si_so(NEW.ma_lhp, -1);
        ELSIF OLD.trang_thai = 'DA_HUY' AND NEW.trang_thai <> 'DA_HUY' THEN
            PERFORM fn_dieu_chinh_si_so(NEW.ma_lhp, +1);
        END IF;
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.trang_thai <> 'DA_HUY' THEN
            PERFORM fn_dieu_chinh_si_so(OLD.ma_lhp, -1);
        END IF;
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_after_ins_upd_del_dang_ky ON dang_ky_hoc_phan;
-- Tac gia: Tô Thị Mai Linh
CREATE TRIGGER trg_after_ins_upd_del_dang_ky
AFTER INSERT OR UPDATE OF trang_thai, ma_lhp OR DELETE ON dang_ky_hoc_phan
FOR EACH ROW
EXECUTE FUNCTION fn_trg_after_iud_dang_ky();

