-- =====================================================================
-- PHAN KIEM THU CUA THANH VIEN 5: TO THI MAI LINH (MSSV: 3120224088)
-- Dong gop vao tep: src/07_tests.sql (Phan 5 + Ca T1-T6)
-- =====================================================================

-- =====================================================================
-- PHAN 5: KIEM THU CUA THANH VIEN 5 (2 Trigger tren dang_ky_hoc_phan)
-- Tac gia: Tô Thị Mai Linh
-- =====================================================================
DO $$
DECLARE v_ss_bd INT; v_ss_sau INT; v_msg TEXT; v_dat BOOLEAN;
BEGIN
    -- Ca 14a & 15a: BEFORE INSERT hop le + AFTER INSERT tang si so
    BEGIN
        SELECT si_so_hien_tai INTO v_ss_bd FROM lop_hoc_phan WHERE ma_lhp = 'LHP026';
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, trang_thai) VALUES ('SV040', 'LHP026', 'DA_DANG_KY');
        SELECT si_so_hien_tai INTO v_ss_sau FROM lop_hoc_phan WHERE ma_lhp = 'LHP026';
        v_dat := (v_ss_sau = v_ss_bd + 1);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_ins_dang_ky (TV5)', 'Hợp lệ (INSERT + AFTER tăng sĩ số)',
            'INSERT INTO dang_ky_hoc_phan(''SV040'', ''LHP026'')',
            'Chèn thành công, sĩ số LHP026 tăng 1',
            'Sĩ số LHP026: ' || v_ss_bd || ' -> ' || v_ss_sau,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 14b: Vi pham BEFORE INSERT (LHP044 day 2/2)
    v_msg := NULL;
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, trang_thai) VALUES ('SV041', 'LHP044', 'DA_DANG_KY');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_ins_dang_ky (TV5)', 'Vi phạm (lớp đầy sĩ số 2/2)',
            'INSERT INTO dang_ky_hoc_phan(''SV041'', ''LHP044'')',
            'Trigger chặn vượt sĩ số tối đa',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%TRIGGER CHẶN [BEFORE INSERT]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca 15b: AFTER UPDATE (DA_DANG_KY -> DA_HUY) & AFTER DELETE giam si so
    BEGIN
        SELECT si_so_hien_tai INTO v_ss_bd FROM lop_hoc_phan WHERE ma_lhp = 'LHP027';
        UPDATE dang_ky_hoc_phan SET trang_thai = 'DA_HUY' WHERE ma_sv = 'SV001' AND ma_lhp = 'LHP027';
        SELECT si_so_hien_tai INTO v_ss_sau FROM lop_hoc_phan WHERE ma_lhp = 'LHP027';
        v_dat := (v_ss_sau = v_ss_bd - 1);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_after_ins_upd_del_dang_ky (TV5)', 'Hợp lệ (AFTER UPDATE giảm sĩ số)',
            'UPDATE dang_ky_hoc_phan SET trang_thai=''DA_HUY'' (SV001, LHP027)',
            'Sĩ số LHP027 tự động giảm 1',
            'Sĩ số LHP027: ' || v_ss_bd || ' -> ' || v_ss_sau,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;


-- =====================================================================
-- PHAN 7 (BO SUNG SAU CHAM THU): ca kiem thu cho cac loi da sua
-- Moi ca ghi du lieu deu duoc hoan tac bang RB001.
-- =====================================================================
-- Tac gia: Tô Thị Mai Linh
DO $$
DECLARE v_msg TEXT; v_dat BOOLEAN; v_a INT; v_b INT; v_a2 INT;
BEGIN
    -- Ca T1: AFTER UPDATE doi lop (ma_lhp) - si so ca hai lop phai khop thuc te
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp) VALUES ('SV036', 'LHP026');
        UPDATE dang_ky_hoc_phan SET ma_lhp = 'LHP028' WHERE ma_sv = 'SV036' AND ma_lhp = 'LHP026';
        SELECT COUNT(*) INTO v_a FROM lop_hoc_phan l WHERE l.ma_lhp = 'LHP026' AND l.si_so_hien_tai =
               (SELECT COUNT(*) FROM dang_ky_hoc_phan d WHERE d.ma_lhp = l.ma_lhp AND d.trang_thai <> 'DA_HUY');
        SELECT COUNT(*) INTO v_b FROM lop_hoc_phan l WHERE l.ma_lhp = 'LHP028' AND l.si_so_hien_tai =
               (SELECT COUNT(*) FROM dang_ky_hoc_phan d WHERE d.ma_lhp = l.ma_lhp AND d.trang_thai <> 'DA_HUY');
        v_dat := (v_a = 1 AND v_b = 1);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_after_ins_upd_del_dang_ky (TV5)', 'Hợp lệ (UPDATE đổi lớp LHP026 -> LHP028)',
            'UPDATE dang_ky_hoc_phan SET ma_lhp=''LHP028'' WHERE ma_sv=''SV036''',
            'Sĩ số cả hai lớp khớp số đăng ký thực tế',
            'Khớp LHP026: ' || v_a || ', LHP028: ' || v_b,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca T2: AFTER DELETE giam si so
    BEGIN
        SELECT si_so_hien_tai INTO v_a FROM lop_hoc_phan WHERE ma_lhp = 'LHP027';
        DELETE FROM dang_ky_hoc_phan WHERE ma_sv = 'SV001' AND ma_lhp = 'LHP027';
        SELECT si_so_hien_tai INTO v_a2 FROM lop_hoc_phan WHERE ma_lhp = 'LHP027';
        v_dat := (v_a2 = v_a - 1);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_after_ins_upd_del_dang_ky (TV5)', 'Hợp lệ (AFTER DELETE giảm sĩ số)',
            'DELETE FROM dang_ky_hoc_phan WHERE ma_sv=''SV001'' AND ma_lhp=''LHP027''',
            'Sĩ số LHP027 giảm 1',
            'Sĩ số LHP027: ' || v_a || ' -> ' || v_a2,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca T3: Vi pham - chen dong DA_DAT vao lop da day -> trigger bao loi ro rang [SI_SO]
    v_msg := NULL;
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, trang_thai, diem_tong_ket) VALUES ('SV040', 'LHP044', 'DA_DAT', 8);
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_after_ins_upd_del_dang_ky (TV5)', 'Vi phạm (thêm vào lớp đầy 2/2)',
            'INSERT INTO dang_ky_hoc_phan(''SV040'',''LHP044'',''DA_DAT'',8)',
            'Báo lỗi [SI_SO] rõ ràng, không còn báo nhầm lỗi giảm sĩ số tối đa',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%[SI_SO]%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca T4: BEFORE INSERT chan R7 khi INSERT truc tiep
    v_msg := NULL;
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp) VALUES ('SV036', 'LHP030');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_ins_dang_ky (TV5)', 'Vi phạm R7 (INSERT trực tiếp thiếu HP trước)',
            'INSERT INTO dang_ky_hoc_phan(''SV036'',''LHP030'')',
            'Trigger chặn: thiếu học phần học trước',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%(R7)%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca T5: BEFORE INSERT chan R8 khi INSERT truc tiep
    v_msg := NULL;
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp) VALUES ('SV036', 'LHP026');
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp) VALUES ('SV036', 'LHP037');
        RAISE EXCEPTION 'khong chan' USING ERRCODE = 'RB002';
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_ins_dang_ky (TV5)', 'Vi phạm R8 (INSERT trực tiếp trùng lịch)',
            'INSERT (SV036,LHP026) rồi INSERT (SV036,LHP037)',
            'Trigger chặn lượt thứ hai: trùng lịch',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%(R8)%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);

    -- Ca T6: BEFORE INSERT chan R6 (da dat mon)
    v_msg := NULL;
    BEGIN
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp) VALUES ('SV036', 'LHP027');
    EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('trg_before_ins_dang_ky (TV5)', 'Vi phạm R6 (INSERT trực tiếp môn đã đạt)',
            'INSERT INTO dang_ky_hoc_phan(''SV036'',''LHP027'')',
            'Trigger chặn: đã đạt/đã đăng ký học phần',
            COALESCE(v_msg, 'Không chặn'),
            CASE WHEN v_msg LIKE '%(R6)%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;
