-- =====================================================================
-- PHAN KIEM THU CUA THANH VIEN 4: PHAN THANH TRUC (MSSV: 3120224161)
-- Dong gop vao tep: src/07_tests.sql (Phan 4)
-- =====================================================================

-- =====================================================================
-- PHAN 4: KIEM THU CUA THANH VIEN 4 (fn_trung_lich & fn_goi_y_lop_hoc_phan)
-- Tac gia: Phan Thanh Trúc
-- =====================================================================
DO $$
DECLARE v_kq BOOLEAN; v_msg TEXT; v_so_lop INT;
BEGIN
    v_kq := fn_kiem_tra_trung_lich('SV007', 'LHP037');
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_kiem_tra_trung_lich (TV4)', 'Hợp lệ (trùng lịch lớp khác)',
            'SELECT fn_kiem_tra_trung_lich(''SV007'', ''LHP037'')',
            'TRUE', UPPER(v_kq::TEXT),
            CASE WHEN v_kq IS TRUE THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    v_kq := fn_kiem_tra_trung_lich('SV036', 'LHP026');
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_kiem_tra_trung_lich (TV4)', 'Hợp lệ (không trùng lịch)',
            'SELECT fn_kiem_tra_trung_lich(''SV036'', ''LHP026'')',
            'FALSE', UPPER(v_kq::TEXT),
            CASE WHEN v_kq IS FALSE THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    v_msg := NULL;
    BEGIN
        PERFORM fn_kiem_tra_trung_lich('SV001', 'LHP999');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_kiem_tra_trung_lich (TV4)', 'Vi phạm (lớp không tồn tại)',
            'SELECT fn_kiem_tra_trung_lich(''SV001'', ''LHP999'')',
            'Báo lỗi [LHP_KHONG_TON_TAI]', COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_msg LIKE '%[LHP_KHONG_TON_TAI]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    SELECT COUNT(*) INTO v_so_lop FROM fn_goi_y_lop_hoc_phan('SV037', 'HK16');
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_goi_y_lop_hoc_phan (TV4)', 'Hợp lệ (SV đang học)',
            'SELECT * FROM fn_goi_y_lop_hoc_phan(''SV037'', ''HK16'')',
            'Trả về bảng lớp hợp lệ (> 0 dòng)',
            'Trả về ' || v_so_lop || ' lớp học phần hợp lệ',
            CASE WHEN v_so_lop > 0 THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    v_msg := NULL;
    BEGIN
        PERFORM * FROM fn_goi_y_lop_hoc_phan('SV046', 'HK16');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_goi_y_lop_hoc_phan (TV4)', 'Vi phạm (SV không DANG_HOC)',
            'SELECT * FROM fn_goi_y_lop_hoc_phan(''SV046'', ''HK16'')',
            'Báo lỗi [SV_KHONG_HOP_LE]', COALESCE(v_msg, 'Không báo lỗi'),
            CASE WHEN v_msg LIKE '%[SV_KHONG_HOP_LE]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

