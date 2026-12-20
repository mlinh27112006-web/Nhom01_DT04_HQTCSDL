-- =====================================================================
-- PHAN KIEM THU CUA THANH VIEN 6: TRUONG HONG NGOC (MSSV: 3120224101)
-- Dong gop vao tep: src/07_tests.sql (Phan 6 + Ca T8)
-- =====================================================================

-- =====================================================================
-- PHAN 6: KIEM THU CUA THANH VIEN 6 (trg_before_upd_lop_hp)
-- Tac gia: Trương Hồng Ngọc
-- =====================================================================
DO $$
DECLARE v_msg TEXT; v_dat BOOLEAN;
BEGIN
    -- Ca 16a: Hop le - Tang si_so_toi_da 2 -> 5
    BEGIN
        UPDATE lop_hoc_phan SET si_so_toi_da = 5 WHERE ma_lhp = 'LHP044';
        v_dat := EXISTS (SELECT 1 FROM lop_hoc_phan WHERE ma_lhp = 'LHP044' AND si_so_toi_da = 5);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_upd_lop_hp (TV6)', 'Hợp lệ (tăng sĩ số tối đa)',
            'UPDATE lop_hoc_phan SET si_so_toi_da = 5 WHERE ma_lhp = ''LHP044''',
            'Cho phép tăng sĩ số tối đa >= sĩ số hiện tại (2)',
            'Cập nhật thành công lên 5',
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 16b: Vi pham R12 - Giam si_so_toi_da xuong 1 (< 2)
    v_msg := NULL;
    BEGIN
        UPDATE lop_hoc_phan SET si_so_toi_da = 1 WHERE ma_lhp = 'LHP044';
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_upd_lop_hp (TV6)', 'Vi phạm R12 (giảm sĩ số < hiện tại)',
            'UPDATE lop_hoc_phan SET si_so_toi_da = 1 WHERE ma_lhp = ''LHP044''',
            'Trigger chặn giảm sĩ số tối đa < sĩ số hiện tại',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%TRIGGER CHẶN [BEFORE UPDATE]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 16c: Vi pham R12 - Doi ma_hp khi lop da co SV dang ky
    v_msg := NULL;
    BEGIN
        UPDATE lop_hoc_phan SET ma_hp = 'HP001' WHERE ma_lhp = 'LHP044';
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_upd_lop_hp (TV6)', 'Vi phạm R12 (đổi mã HP khi đã có SV)',
            'UPDATE lop_hoc_phan SET ma_hp = ''HP001'' WHERE ma_lhp = ''LHP044''',
            'Trigger chặn đổi học phần/học kỳ khi đã có SV',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%TRIGGER CHẶN [BEFORE UPDATE]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;



-- Tac gia: Trương Hồng Ngọc
DO $$
DECLARE v_mv_truoc INT; v_mv_stale INT; v_mv_sau INT; v_dat BOOLEAN;
BEGIN
    -- Ca T8: Materialized view co do tre cho den khi REFRESH
    BEGIN
        SELECT si_so_hien_tai INTO v_mv_truoc FROM mv_thong_ke_dang_ky_lhp WHERE ma_lhp = 'LHP026';
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp) VALUES ('SV040', 'LHP026');
        SELECT si_so_hien_tai INTO v_mv_stale FROM mv_thong_ke_dang_ky_lhp WHERE ma_lhp = 'LHP026';
        REFRESH MATERIALIZED VIEW mv_thong_ke_dang_ky_lhp;
        SELECT si_so_hien_tai INTO v_mv_sau FROM mv_thong_ke_dang_ky_lhp WHERE ma_lhp = 'LHP026';
        v_dat := (v_mv_stale = v_mv_truoc AND v_mv_sau = v_mv_truoc + 1);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('mv_thong_ke_dang_ky_lhp (TV6)', 'Độ trễ dữ liệu của Materialized View',
            'INSERT đăng ký mới, đọc MV, REFRESH, đọc lại MV',
            'MV chưa đổi trước REFRESH, tăng 1 sau REFRESH',
            'Trước: ' || v_mv_truoc || ' | khi cũ: ' || v_mv_stale || ' | sau REFRESH: ' || v_mv_sau,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

-- =====================================================================
-- XUAT BANG TONG HOP KET QUA KIEM THU TOAN DU AN (CHUP ANH HINH 4.1)
-- =====================================================================
SELECT stt, doi_tuong, loai_ca, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia
FROM ket_qua_kiem_thu
ORDER BY stt;
