-- =====================================================================
-- PHAN THU TUC & HAM CUA THANH VIEN 3: THAI NGUYEN AN (3120224001)
-- Dong gop vao tep: src/04_procedures.sql & src/05_functions.sql
-- =====================================================================

-- ---------------------------------------------------------------------
-- THỦ TỤC 3: sp_mo_lop_hoc_phan_hang_loat (DEFAULT, FOREACH, INOUT)
-- ---------------------------------------------------------------------
-- Tac gia: Thái Nguyên An
CREATE OR REPLACE PROCEDURE sp_mo_lop_hoc_phan_hang_loat(
    IN    p_ma_hk          VARCHAR(10),
    IN    p_ds_ma_hp       VARCHAR(12)[],
    IN    p_giang_vien     VARCHAR(100) DEFAULT 'Đang phân công giảng viên',
    IN    p_si_so_toi_da   INT          DEFAULT 60,
    INOUT p_so_lop_da_tao  INT          DEFAULT 0
) LANGUAGE plpgsql AS $$
DECLARE
    v_ma_hp       VARCHAR(12);
    v_hk_tt       VARCHAR(20);
    v_so_thu_tu   INT;
    v_nhom_max    INT;
    v_ma_lhp_moi  VARCHAR(15);
    v_ten_nhom    VARCHAR(30);
BEGIN
    p_so_lop_da_tao := 0;

    IF p_ds_ma_hp IS NULL OR COALESCE(array_length(p_ds_ma_hp, 1), 0) = 0 THEN
        RAISE EXCEPTION 'LỖI MỞ LỚP [DANH_SACH_RONG]: Danh sách mã học phần rỗng.';
    END IF;
    IF p_si_so_toi_da IS NULL OR p_si_so_toi_da <= 0 THEN
        RAISE EXCEPTION 'LỖI MỞ LỚP [SI_SO_KHONG_HOP_LE]: Sĩ số tối đa phải > 0 (nhận %).', p_si_so_toi_da;
    END IF;

    SELECT trang_thai INTO v_hk_tt FROM hoc_ky WHERE ma_hk = p_ma_hk FOR SHARE;
    IF NOT FOUND OR v_hk_tt = 'DA_KET_THUC' THEN
        RAISE EXCEPTION 'LỖI MỞ LỚP [HOC_KY_KHONG_HOP_LE]: Học kỳ "%" không tồn tại hoặc đã kết thúc.', p_ma_hk;
    END IF;

    PERFORM pg_advisory_xact_lock(hashtext('sp_mo_lop_hoc_phan_hang_loat'));

    SELECT COALESCE(MAX(SUBSTRING(ma_lhp FROM '^LHP([0-9]+)$')::INT), 0)
      INTO v_so_thu_tu FROM lop_hoc_phan;

    FOREACH v_ma_hp IN ARRAY p_ds_ma_hp LOOP
        IF v_ma_hp IS NULL OR NOT EXISTS (SELECT 1 FROM hoc_phan WHERE ma_hp = v_ma_hp) THEN
            RAISE EXCEPTION 'LỖI MỞ LỚP [HOC_PHAN_KHONG_TON_TAI]: Học phần "%" không tồn tại.', COALESCE(v_ma_hp, 'NULL');
        END IF;

        SELECT COALESCE(MAX(SUBSTRING(ten_nhom FROM '^N([0-9]+)$')::INT), 0) + 1
          INTO v_nhom_max
          FROM lop_hoc_phan WHERE ma_hp = v_ma_hp AND ma_hk = p_ma_hk;

        v_so_thu_tu  := v_so_thu_tu + 1;
        v_ma_lhp_moi := 'LHP' || LPAD(v_so_thu_tu::TEXT, 3, '0');
        v_ten_nhom   := 'N' || LPAD(v_nhom_max::TEXT, 2, '0');

        INSERT INTO lop_hoc_phan (ma_lhp, ma_hp, ma_hk, ten_nhom, giang_vien,
                                  si_so_toi_da, si_so_hien_tai, trang_thai)
        VALUES (v_ma_lhp_moi, v_ma_hp, p_ma_hk, v_ten_nhom, p_giang_vien,
                p_si_so_toi_da, 0, 'DANG_MO');

        p_so_lop_da_tao := p_so_lop_da_tao + 1;
    END LOOP;

    RAISE NOTICE 'Đã mở % lớp học phần cho học kỳ %.', p_so_lop_da_tao, p_ma_hk;
EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'LỖI MỞ LỚP [TRUNG_LOP]: Mã lớp hoặc nhóm bị trùng, giao dịch được hoàn tác.';
END;
$$;

-- ---------------------------------------------------------------------
-- HÀM 2: fn_kiem_tra_giao_tiet (Vô hướng BOOLEAN - IMMUTABLE STRICT)
-- ---------------------------------------------------------------------
-- Tac gia: Thái Nguyên An
CREATE OR REPLACE FUNCTION fn_kiem_tra_giao_tiet(
    p_tiet_bd1 INT, p_tiet_kt1 INT,
    p_tiet_bd2 INT, p_tiet_kt2 INT
) RETURNS BOOLEAN
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $$
    SELECT GREATEST(p_tiet_bd1, p_tiet_bd2) <= LEAST(p_tiet_kt1, p_tiet_kt2);
$$;

COMMENT ON FUNCTION fn_kiem_tra_giao_tiet(INT, INT, INT, INT) IS
'R8: TRUE neu hai khoang tiet hoc giao nhau. IMMUTABLE STRICT.';

