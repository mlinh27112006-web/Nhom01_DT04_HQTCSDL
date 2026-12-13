-- =====================================================================
-- PHAN KIEM THU CUA THANH VIEN 2: TRAN XUAN NHAT HAO (3120221167)
-- Dong gop vao tep: src/07_tests.sql (Phan 2)
-- =====================================================================

-- =====================================================================
-- PHAN 2: KIEM THU CUA THANH VIEN 2 (sp_huy_dang_ky & fn_tinh_tong_tin_chi)
-- Tac gia: Trần Xuân Nhật Hào
-- =====================================================================
DO $$
DECLARE
    v_tb TEXT; v_msg TEXT; v_ss_truoc INT; v_ss_sau INT; v_dat BOOLEAN; v_tc INT;
BEGIN
    -- Ca 8a: Hop le - SV001 huy lop LHP027 trong thoi han HK16
    BEGIN
        SELECT si_so_hien_tai INTO v_ss_truoc FROM lop_hoc_phan WHERE ma_lhp = 'LHP027';
        CALL sp_huy_dang_ky_hoc_phan('SV001', 'LHP027', v_tb, 'Đổi kế hoạch học tập');
        SELECT si_so_hien_tai INTO v_ss_sau FROM lop_hoc_phan WHERE ma_lhp = 'LHP027';
        v_dat := (v_ss_sau = v_ss_truoc - 1) AND EXISTS (
            SELECT 1 FROM dang_ky_hoc_phan WHERE ma_sv = 'SV001' AND ma_lhp = 'LHP027' AND trang_thai = 'DA_HUY'
        );
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_huy_dang_ky_hoc_phan (TV2)', 'Hợp lệ (hủy trong hạn)',
            'CALL sp_huy_dang_ky_hoc_phan(''SV001'', ''LHP027'', ...)',
            'Hủy sang DA_HUY, sĩ số LHP027 tự động giảm 1',
            COALESCE(v_tb, 'Lỗi'),
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 8b: Vi pham - Huy lop SV036 chua dang ky
    v_msg := NULL;
    BEGIN
        CALL sp_huy_dang_ky_hoc_phan('SV036', 'LHP027', v_tb, 'Hủy nhầm');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_huy_dang_ky_hoc_phan (TV2)', 'Vi phạm (không có ĐK hiệu lực)',
            'CALL sp_huy_dang_ky_hoc_phan(''SV036'', ''LHP027'', ...)',
            'Báo lỗi [KHONG_TIM_THAY]',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_msg LIKE '%[KHONG_TIM_THAY]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 8c: Vi pham - Qua han huy dang ky
    v_msg := NULL;
    BEGIN
        UPDATE hoc_ky SET han_huy_dang_ky = ngay_bat_dau WHERE ma_hk = 'HK16';
        BEGIN
            CALL sp_huy_dang_ky_hoc_phan('SV001', 'LHP027', v_tb, 'Hủy trễ hạn');
        EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
        END;
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_huy_dang_ky_hoc_phan (TV2)', 'Vi phạm (quá hạn hủy)',
            'CALL sp_huy_dang_ky_hoc_phan(''SV001'', ''LHP027'') sau hạn hủy',
            'Báo lỗi [QUA_HAN_HUY]',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_msg LIKE '%[QUA_HAN_HUY]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 9a: Hop le - fn_tinh_tong_tin_chi_hk('SV001', 'HK16') -> 6 tin chi
    v_tc := fn_tinh_tong_tin_chi_hk('SV001', 'HK16');
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_tinh_tong_tin_chi_hk (TV2)', 'Hợp lệ (SV001 tại HK16)',
            'SELECT fn_tinh_tong_tin_chi_hk(''SV001'', ''HK16'')',
            '6 tín chỉ (LHP027 3TC + LHP035 3TC)',
            v_tc || ' tín chỉ',
            CASE WHEN v_tc = 6 THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 9b: Vi pham - Sinh vien khong ton tai SV999
    v_msg := NULL;
    BEGIN
        v_tc := fn_tinh_tong_tin_chi_hk('SV999', 'HK16');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_tinh_tong_tin_chi_hk (TV2)', 'Vi phạm (SV không tồn tại)',
            'SELECT fn_tinh_tong_tin_chi_hk(''SV999'', ''HK16'')',
            'Báo lỗi [SV_KHONG_TON_TAI]',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_msg LIKE '%[SV_KHONG_TON_TAI]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

