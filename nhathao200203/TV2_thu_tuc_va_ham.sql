-- =====================================================================
-- PHAN THU TUC & HAM CUA THANH VIEN 2: TRAN XUAN NHAT HAO (3120221167)
-- Dong gop vao tep: src/04_procedures.sql & src/05_functions.sql
-- =====================================================================

-- ---------------------------------------------------------------------
-- THỦ TỤC 2: sp_huy_dang_ky_hoc_phan (Hiện thực quy tắc R10, R11)
-- ---------------------------------------------------------------------
-- Tac gia: Trần Xuân Nhật Hào
CREATE OR REPLACE PROCEDURE sp_huy_dang_ky_hoc_phan(
    IN  p_ma_sv     VARCHAR(12),
    IN  p_ma_lhp    VARCHAR(15),
    OUT p_thong_bao TEXT,
    IN  p_ly_do     VARCHAR(200) DEFAULT 'Sinh viên hủy đăng ký trong thời hạn'
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ma_dk         INT;
    v_ma_hk         VARCHAR(10);
    v_han_huy       DATE;
    v_hk_trang_thai VARCHAR(20);
BEGIN
    SELECT dk.ma_dk, hk.ma_hk, hk.han_huy_dang_ky, hk.trang_thai
      INTO v_ma_dk, v_ma_hk, v_han_huy, v_hk_trang_thai
      FROM dang_ky_hoc_phan dk
      JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
      JOIN hoc_ky hk        ON lhp.ma_hk = hk.ma_hk
     WHERE dk.ma_sv = p_ma_sv
       AND dk.ma_lhp = p_ma_lhp
       AND dk.trang_thai = 'DA_DANG_KY'
       FOR UPDATE OF dk;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'LỖI HỦY ĐĂNG KÝ [KHONG_TIM_THAY]: Không có đăng ký hiệu lực của SV "%" ở lớp "%".',
            p_ma_sv, p_ma_lhp;
    END IF;

    IF v_hk_trang_thai <> 'DANG_MO' OR CURRENT_DATE > v_han_huy THEN
        RAISE EXCEPTION 'LỖI HỦY ĐĂNG KÝ [QUA_HAN_HUY]: Đã quá hạn hủy (%) của học kỳ "%".',
            v_han_huy, v_ma_hk;
    END IF;

    UPDATE dang_ky_hoc_phan
       SET trang_thai = 'DA_HUY',
           ghi_chu    = p_ly_do
     WHERE ma_dk = v_ma_dk;

    p_thong_bao := FORMAT('Đã hủy thành công đăng ký lớp %s của SV %s (Mã ĐK: %s).',
                          p_ma_lhp, p_ma_sv, v_ma_dk);
END;
$$;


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

