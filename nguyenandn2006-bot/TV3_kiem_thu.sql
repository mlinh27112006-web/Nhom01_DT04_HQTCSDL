-- =====================================================================
-- PHAN KIEM THU CUA THANH VIEN 3: THAI NGUYEN AN (3120224001)
-- Dong gop vao tep: src/07_tests.sql (Phan 3)
-- =====================================================================

-- =====================================================================
-- PHAN 3: KIEM THU CUA THANH VIEN 3 (sp_mo_lop_hang_loat & fn_giao_tiet)
-- Tac gia: Thái Nguyên An
-- =====================================================================
DO $$
DECLARE v_so INT := 0; v_chi_tiet TEXT; v_tt TEXT; v_dat BOOLEAN;
BEGIN
    BEGIN
        CALL sp_mo_lop_hoc_phan_hang_loat('HK16', ARRAY['HP001','HP002'], 'ThS. Kiểm Thử', 60, v_so);
        SELECT STRING_AGG(ma_lhp || '/' || ma_hp || '/' || ten_nhom, ', ' ORDER BY ma_lhp)
          INTO v_chi_tiet FROM lop_hoc_phan WHERE giang_vien = 'ThS. Kiểm Thử';
        v_dat := v_so = 2 AND v_chi_tiet = 'LHP046/HP001/N02, LHP047/HP002/N02';
        v_tt  := FORMAT('Đã tạo %s lớp: %s', v_so, v_chi_tiet);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_mo_lop_hoc_phan_hang_loat (TV3)', 'Hợp lệ',
            'CALL sp_mo_lop_hoc_phan_hang_loat(''HK16'', ARRAY[''HP001'',''HP002''], ...)',
            'Tạo 2 lớp mới nhóm N02: LHP046 (HP001), LHP047 (HP002)', v_tt,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

DO $$
DECLARE v_so INT := 0; v_tt TEXT; v_dat BOOLEAN; r RECORD;
BEGIN
    BEGIN
        CALL sp_mo_lop_hoc_phan_hang_loat('HK17', ARRAY['HP006'], p_so_lop_da_tao => v_so);
        SELECT * INTO r FROM lop_hoc_phan WHERE ma_hk = 'HK17' AND ma_hp = 'HP006';
        v_dat := v_so = 1 AND r.giang_vien = 'Đang phân công giảng viên'
                 AND r.si_so_toi_da = 60 AND r.ten_nhom = 'N01';
        v_tt  := FORMAT('%s lớp; GV="%s"; sĩ số tối đa=%s; nhóm=%s', v_so, r.giang_vien, r.si_so_toi_da, r.ten_nhom);
        RAISE EXCEPTION 'rollback ca kiem thu' USING ERRCODE = 'RB001';
    EXCEPTION WHEN SQLSTATE 'RB001' THEN NULL;
    END;
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_mo_lop_hoc_phan_hang_loat (TV3)', 'Hợp lệ (tham số DEFAULT)',
            'CALL sp_mo_lop_hoc_phan_hang_loat(''HK17'', ARRAY[''HP006''])',
            '1 lớp N01, GV mặc định, sĩ số tối đa 60', v_tt,
            CASE WHEN v_dat THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

DO $$
DECLARE v_so INT := 0; v_msg TEXT; v_soluong INT;
        v_ca TEXT[][] := ARRAY[
          ['HK12','HP001','HOC_KY_KHONG_HOP_LE','Vi phạm (học kỳ đã kết thúc)'],
          ['HK99','HP001','HOC_KY_KHONG_HOP_LE','Vi phạm (học kỳ không tồn tại)'],
          ['HK16','HP999','HOC_PHAN_KHONG_TON_TAI','Vi phạm (học phần không tồn tại)']];
        i INT;
BEGIN
    FOR i IN 1 .. 3 LOOP
        v_msg := NULL;
        BEGIN
            CALL sp_mo_lop_hoc_phan_hang_loat(v_ca[i][1], ARRAY['HP001', v_ca[i][2]], 'GV', 60, v_so);
        EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM;
        END;
        INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
        VALUES ('sp_mo_lop_hoc_phan_hang_loat (TV3)', v_ca[i][4],
                FORMAT('CALL sp_mo_lop_hoc_phan_hang_loat(%L, ARRAY[''HP001'',%L])', v_ca[i][1], v_ca[i][2]),
                'Báo lỗi ' || v_ca[i][3],
                COALESCE(v_msg, 'Không báo lỗi'),
                CASE WHEN v_msg LIKE '%[' || v_ca[i][3] || ']%' THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
    END LOOP;
    SELECT COUNT(*) INTO v_soluong FROM lop_hoc_phan WHERE giang_vien = 'GV';
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('sp_mo_lop_hoc_phan_hang_loat (TV3)', 'Tính nguyên tử (all-or-nothing)',
            'SELECT COUNT(*) FROM lop_hoc_phan WHERE giang_vien = ''GV''', '0 lớp rác sau các ca lỗi',
            v_soluong || ' lớp', CASE WHEN v_soluong = 0 THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

DO $$
DECLARE v_ca TEXT[][] := ARRAY[
          ['1','3','3','4','t','Hợp lệ (giao tiết 3)'],
          ['1','2','3','4','f','Hợp lệ (rời nhau)'],
          ['3','3','3','3','t','Biên (trùng đúng 1 tiết)'],
          ['1','2','2','5','t','Biên (chạm tiết 2)'],
          ['5','8','1','4','f','Đảo thứ tự hai khoảng']];
        i INT; v_kq BOOLEAN;
BEGIN
    FOR i IN 1 .. array_length(v_ca, 1) LOOP
        v_kq := fn_kiem_tra_giao_tiet(v_ca[i][1]::INT, v_ca[i][2]::INT, v_ca[i][3]::INT, v_ca[i][4]::INT);
        INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
        VALUES ('fn_kiem_tra_giao_tiet (TV3)', v_ca[i][6],
                FORMAT('SELECT fn_kiem_tra_giao_tiet(%s,%s,%s,%s)', v_ca[i][1], v_ca[i][2], v_ca[i][3], v_ca[i][4]),
                CASE v_ca[i][5] WHEN 't' THEN 'TRUE' ELSE 'FALSE' END,
                UPPER(v_kq::TEXT), CASE WHEN v_kq = (v_ca[i][5] = 't') THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
    END LOOP;
    v_kq := fn_kiem_tra_giao_tiet(1, NULL, 3, 4);
    INSERT INTO ket_qua_kiem_thu (doi_tuong, loai_ca, lenh_thuc_thi, ket_qua_mong_doi, ket_qua_thuc_te, danh_gia)
    VALUES ('fn_kiem_tra_giao_tiet (TV3)', 'STRICT (tham số NULL)', 'SELECT fn_kiem_tra_giao_tiet(1,NULL,3,4)',
            'NULL', COALESCE(v_kq::TEXT, 'NULL'), CASE WHEN v_kq IS NULL THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

