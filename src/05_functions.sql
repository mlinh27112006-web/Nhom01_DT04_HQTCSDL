-- =====================================================================
-- 05_functions.sql  |  4 Ham do nguoi dung dinh nghia (CLO3)
-- Ham 1 (fn_tinh_tong_tin_chi_hk) : Thanh vien 2 (STABLE)
-- Ham 2 (fn_kiem_tra_giao_tiet)   : Thanh vien 3 (IMMUTABLE STRICT)
-- Ham 3 (fn_kiem_tra_trung_lich)  : Thanh vien 4 (Phan Thanh Truc - STABLE)
-- Ham 4 (fn_goi_y_lop_hoc_phan)   : Thanh vien 4 (Phan Thanh Truc - RETURNS TABLE, STABLE)
-- =====================================================================

-- ---------------------------------------------------------------------
-- HÀM 1: fn_tinh_tong_tin_chi_hk (Vô hướng INT - STABLE)
-- ---------------------------------------------------------------------
-- Tac gia: Trần Xuân Nhật Hào
CREATE OR REPLACE FUNCTION fn_tinh_tong_tin_chi_hk(
    p_ma_sv VARCHAR(12),
    p_ma_hk VARCHAR(10)
) RETURNS INT
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tong INT;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sinh_vien WHERE ma_sv = p_ma_sv) THEN
        RAISE EXCEPTION 'LỖI HÀM [SV_KHONG_TON_TAI]: Sinh viên "%" không tồn tại.', p_ma_sv;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM hoc_ky WHERE ma_hk = p_ma_hk) THEN
        RAISE EXCEPTION 'LỖI HÀM [HOC_KY_KHONG_TON_TAI]: Học kỳ "%" không tồn tại.', p_ma_hk;
    END IF;

    SELECT COALESCE(SUM(hp.so_tin_chi), 0)::INT
      INTO v_tong
      FROM dang_ky_hoc_phan dk
      JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
      JOIN hoc_phan hp      ON lhp.ma_hp = hp.ma_hp
     WHERE dk.ma_sv = p_ma_sv
       AND lhp.ma_hk = p_ma_hk
       AND dk.trang_thai IN ('DA_DANG_KY', 'DA_DAT');

    RETURN v_tong;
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

-- ---------------------------------------------------------------------
-- HÀM 3: fn_kiem_tra_trung_lich (Vô hướng BOOLEAN - STABLE)
-- ---------------------------------------------------------------------
-- Tac gia: Phan Thanh Trúc
CREATE OR REPLACE FUNCTION fn_kiem_tra_trung_lich(
    p_ma_sv  VARCHAR(12),
    p_ma_lhp VARCHAR(15)
)
RETURNS BOOLEAN
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_ma_hk          VARCHAR(10);
    v_exists_lhp     BOOLEAN;
    v_exists_sv      BOOLEAN;
    v_co_trung       BOOLEAN := FALSE;
BEGIN
    SELECT EXISTS (SELECT 1 FROM lop_hoc_phan WHERE ma_lhp = p_ma_lhp)
    INTO v_exists_lhp;

    IF NOT v_exists_lhp THEN
        RAISE EXCEPTION 'LỖI HÀM [LHP_KHONG_TON_TAI]: Lớp học phần "%" không tồn tại.', p_ma_lhp;
    END IF;

    SELECT EXISTS (SELECT 1 FROM sinh_vien WHERE ma_sv = p_ma_sv)
    INTO v_exists_sv;

    IF NOT v_exists_sv THEN
        RAISE EXCEPTION 'LỖI HÀM [SV_KHONG_TON_TAI]: Sinh viên "%" không tồn tại.', p_ma_sv;
    END IF;

    SELECT ma_hk INTO v_ma_hk
    FROM lop_hoc_phan
    WHERE ma_lhp = p_ma_lhp;

    SELECT EXISTS (
        SELECT 1
        FROM lich_hoc lh_moi
        JOIN dang_ky_hoc_phan dk
             ON dk.ma_sv = p_ma_sv
            AND dk.trang_thai = 'DA_DANG_KY'
        JOIN lop_hoc_phan lhp_cu
             ON dk.ma_lhp = lhp_cu.ma_lhp
            AND lhp_cu.ma_hk = v_ma_hk
            AND lhp_cu.ma_lhp <> p_ma_lhp
        JOIN lich_hoc lh_cu
             ON lh_cu.ma_lhp = lhp_cu.ma_lhp
        WHERE lh_moi.ma_lhp = p_ma_lhp
          AND lh_moi.thu_trong_tuan = lh_cu.thu_trong_tuan
          AND GREATEST(lh_moi.tiet_bat_dau, lh_cu.tiet_bat_dau)
              <= LEAST(lh_moi.tiet_ket_thuc, lh_cu.tiet_ket_thuc)
    ) INTO v_co_trung;

    RETURN COALESCE(v_co_trung, FALSE);
END;
$$;

COMMENT ON FUNCTION fn_kiem_tra_trung_lich(VARCHAR, VARCHAR) IS
'Kiem tra trung lich hoc giua lop p_ma_lhp voi cac lop DA_DANG_KY cua sinh vien p_ma_sv trong cung hoc ky.';

-- ---------------------------------------------------------------------
-- HÀM 4: fn_goi_y_lop_hoc_phan (Trả về bảng RETURNS TABLE - STABLE)
-- ---------------------------------------------------------------------
-- Tac gia: Phan Thanh Trúc
CREATE OR REPLACE FUNCTION fn_goi_y_lop_hoc_phan(
    p_ma_sv VARCHAR(12),
    p_ma_hk VARCHAR(10)
)
RETURNS TABLE (
    ma_lhp          VARCHAR(15),
    ma_hp           VARCHAR(12),
    ten_hp          VARCHAR(150),
    so_tin_chi      SMALLINT,
    giang_vien      VARCHAR(100),
    so_cho_con_lai  INT,
    lich_hoc_tom_tat TEXT
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM sinh_vien
        WHERE ma_sv = p_ma_sv
          AND trang_thai = 'DANG_HOC'
    ) THEN
        RAISE EXCEPTION
            'LỖI HÀM [SV_KHONG_HOP_LE]: Sinh viên "%" không hợp lệ hoặc không ở trạng thái DANG_HOC.',
            p_ma_sv;
    END IF;

    RETURN QUERY
    SELECT
        lhp.ma_lhp,
        hp.ma_hp,
        hp.ten_hp,
        hp.so_tin_chi,
        lhp.giang_vien,
        (lhp.si_so_toi_da - lhp.si_so_hien_tai)::INT AS so_cho_con_lai,
        COALESCE(
            STRING_AGG(
                'T' || lh.thu_trong_tuan || ' (' || lh.tiet_bat_dau || '-' || lh.tiet_ket_thuc || ')',
                ', '
                ORDER BY lh.thu_trong_tuan, lh.tiet_bat_dau
            ),
            'Chưa xếp lịch'
        ) AS lich_hoc_tom_tat
    FROM lop_hoc_phan lhp
    JOIN hoc_phan hp
         ON lhp.ma_hp = hp.ma_hp
    LEFT JOIN lich_hoc lh
         ON lhp.ma_lhp = lh.ma_lhp
    WHERE lhp.ma_hk = p_ma_hk
      AND lhp.trang_thai = 'DANG_MO'
      AND lhp.si_so_hien_tai < lhp.si_so_toi_da
      AND NOT EXISTS (
          SELECT 1
          FROM dang_ky_hoc_phan dk1
          JOIN lop_hoc_phan lhp1 ON dk1.ma_lhp = lhp1.ma_lhp
          WHERE dk1.ma_sv = p_ma_sv
            AND lhp1.ma_hp = hp.ma_hp
            AND dk1.trang_thai IN ('DA_DANG_KY', 'DA_DAT')
      )
      AND NOT EXISTS (
          SELECT 1
          FROM hoc_phan_truoc hpt
          WHERE hpt.ma_hp = hp.ma_hp
            AND hpt.bat_buoc_dat = TRUE
            AND NOT EXISTS (
                SELECT 1
                FROM dang_ky_hoc_phan dk3
                JOIN lop_hoc_phan lhp3 ON dk3.ma_lhp = lhp3.ma_lhp
                WHERE dk3.ma_sv = p_ma_sv
                  AND lhp3.ma_hp = hpt.ma_hp_truoc
                  AND dk3.trang_thai = 'DA_DAT'
            )
      )
      AND NOT fn_kiem_tra_trung_lich(p_ma_sv, lhp.ma_lhp)
    GROUP BY
        lhp.ma_lhp, hp.ma_hp, hp.ten_hp, hp.so_tin_chi,
        lhp.giang_vien, lhp.si_so_toi_da, lhp.si_so_hien_tai
    ORDER BY
        hp.ma_hp, lhp.ma_lhp;
END;
$$;
