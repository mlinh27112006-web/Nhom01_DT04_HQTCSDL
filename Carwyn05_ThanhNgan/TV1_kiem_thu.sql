-- =====================================================================
-- PHAN KIEM THU CUA THANH VIEN 1: VO THI THANH NGAN (MSSV: 3120223127)
-- Dong gop vao tep: src/07_tests.sql (Phan 1 + Ca T7)
-- =====================================================================

-- =====================================================================
-- PHAN 1: KIEM THU CUA THANH VIEN 1 (sp_dang_ky_hoc_phan - 7 ca)
-- Tac gia: Võ Thị Thanh Ngân
-- =====================================================================
DO $$
DECLARE
    v_ma_dk INT; v_tb TEXT; v_msg TEXT; v_state TEXT;
    v_si_so_truoc INT; v_si_so_sau INT; v_dat BOOLEAN;
BEGIN
    -- Ca 1: Hop le - SV036 dang ky LHP026 (HP006)
    BEGIN
        SELECT si_so_hien_tai INTO v_si_so_truoc FROM lop_hoc_phan WHERE ma_lhp = 'LHP026';
        CALL sp_dang_ky_hoc_phan('SV036', 'LHP026', v_ma_dk, v_tb, 'Đăng ký trực tuyến');
        SELECT si_so_hien_tai INTO v_si_so_sau FROM lop_hoc_phan WHERE ma_lhp = 'LHP026';
        v_dat := (v_ma_dk IS NOT NULL) AND (v_si_so_sau = v_si_so_truoc + 1);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Hợp lệ',
            'CALL sp_dang_ky_hoc_phan(''SV036'', ''LHP026'', ...)',
            'Đăng ký thành công, sĩ số LHP026 tăng 1',
            COALESCE(v_tb, 'Lỗi không mong muốn'),
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 2: Vi pham Buoc 2 - Thieu HP004 khi dang ky LHP030 (HP005)
    v_msg := NULL; v_state := NULL;
    BEGIN
        CALL sp_dang_ky_hoc_phan('SV036', 'LHP030', v_ma_dk, v_tb, 'Kiểm thử thiếu HP trước');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; v_state := SQLSTATE;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Vi phạm B2 (thiếu HP trước)',
            'CALL sp_dang_ky_hoc_phan(''SV036'', ''LHP030'', ...)',
            'Chặn tại Bước 2 (U0002): thiếu HP004',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_state = 'U0002' AND v_msg LIKE '%[THIEU_HOC_PHAN_TRUOC]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 3: Vi pham Buoc 3 - Trung lich Thu 2 tiet 1-2 giua LHP026 va LHP037
    v_msg := NULL; v_state := NULL;
    BEGIN
        CALL sp_dang_ky_hoc_phan('SV036', 'LHP026', v_ma_dk, v_tb, 'Đăng ký lớp 1');
        BEGIN
            CALL sp_dang_ky_hoc_phan('SV036', 'LHP037', v_ma_dk, v_tb, 'Kiểm thử trùng lịch');
        EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; v_state := SQLSTATE;
        END;
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Vi phạm B3 (trùng lịch)',
            'CALL sp_dang_ky_hoc_phan(''SV036'', ''LHP037'', ...) sau LHP026',
            'Chặn tại Bước 3 (U0003): trùng Thứ 2 tiết 1-2',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_state = 'U0003' AND v_msg LIKE '%[TRUNG_LICH_HOC]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 4: Vi pham Buoc 4 - Lop LHP044 da day si so (2/2)
    v_msg := NULL; v_state := NULL;
    BEGIN
        CALL sp_dang_ky_hoc_phan('SV036', 'LHP044', v_ma_dk, v_tb, 'Kiểm thử hết sĩ số');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; v_state := SQLSTATE;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Vi phạm B4 (hết sĩ số)',
            'CALL sp_dang_ky_hoc_phan(''SV036'', ''LHP044'', ...)',
            'Chặn tại Bước 4 (U0004): lớp LHP044 đầy 2/2',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_state = 'U0004' AND v_msg LIKE '%[HET_SI_SO]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 5: Vi pham Buoc 1 - Sinh vien BAO_LUU (SV046)
    v_msg := NULL; v_state := NULL;
    BEGIN
        CALL sp_dang_ky_hoc_phan('SV046', 'LHP026', v_ma_dk, v_tb, 'Kiểm thử SV bảo lưu');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; v_state := SQLSTATE;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Vi phạm B1 (SV bảo lưu)',
            'CALL sp_dang_ky_hoc_phan(''SV046'', ''LHP026'', ...)',
            'Chặn tại Bước 1 (U0001): SV046 bảo lưu',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_state = 'U0001' AND v_msg LIKE '%[SV_KHONG_HOP_LE]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 6: Vi pham Buoc 1 - Da dat mon HP001 (LHP027)
    v_msg := NULL; v_state := NULL;
    BEGIN
        CALL sp_dang_ky_hoc_phan('SV036', 'LHP027', v_ma_dk, v_tb, 'Kiểm thử học lại môn đã đạt');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; v_state := SQLSTATE;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Vi phạm B1 (đã đạt môn)',
            'CALL sp_dang_ky_hoc_phan(''SV036'', ''LHP027'', ...)',
            'Chặn tại Bước 1 (U0001): SV036 đã đạt HP001',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_state = 'U0001' AND v_msg LIKE '%[DA_DAT_MON]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 7: Khoi phuc dang ky da huy (DA_HUY -> DA_DANG_KY)
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, trang_thai, ghi_chu)
        VALUES ('SV037', 'LHP026', 'DA_HUY', 'Hủy tạm để test khôi phục');
        CALL sp_dang_ky_hoc_phan('SV037', 'LHP026', v_ma_dk, v_tb, 'Đăng ký khôi phục');
        v_dat := (v_ma_dk IS NOT NULL) AND EXISTS (
            SELECT 1 FROM dang_ky_hoc_phan
            WHERE ma_sv = 'SV037' AND ma_lhp = 'LHP026' AND trang_thai = 'DA_DANG_KY'
        );
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Hợp lệ (khôi phục bản ghi DA_HUY)',
            'CALL sp_dang_ky_hoc_phan(''SV037'', ''LHP026'', ...) khi đã có DA_HUY',
            'Khôi phục sang DA_DANG_KY, giữ nguyên ma_dk, không lỗi UNIQUE',
            COALESCE(v_tb, 'Lỗi'),
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;



-- Tac gia: Võ Thị Thanh Ngân
DO $$
DECLARE v_msg TEXT; v_state TEXT; v_ma_dk INT; v_tb TEXT;
BEGIN
    -- Ca T7: R13 - vuot gioi han tin chi/hoc ky (doi tin chi trong giao dich roi hoan tac)
    BEGIN
        UPDATE hoc_phan SET so_tin_chi = 10 WHERE ma_hp IN ('HP012', 'HP020', 'HP021');
        CALL sp_dang_ky_hoc_phan('SV002', 'LHP038', v_ma_dk, v_tb);
        RAISE EXCEPTION 'khong chan' USING ERRCODE = 'RB002';
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; v_state := SQLSTATE;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_dang_ky_hoc_phan (TV1)', 'Vi phạm R13 (vượt 25 tín chỉ/học kỳ)',
            'CALL sp_dang_ky_hoc_phan(''SV002'', ''LHP038'', ...) khi HP012/HP020/HP021 = 10 tín chỉ',
            'Chặn (U0005): [VUOT_TIN_CHI]',
            COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_state = 'U0005' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;
