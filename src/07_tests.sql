-- =====================================================================
-- 07_tests.sql  |  Bo kiem thu hop nhat cua ca 6 thanh vien (CLO2 - CLO4)
-- Moi ca ghi du lieu deu duoc hoan tac (RB001) nen chay lai bao nhieu lan
-- van giu nguyen 100% du lieu goc va cho ket qua DAT tuyet doi.
-- =====================================================================

DROP TABLE IF EXISTS ket_qua_kiem_thu;
CREATE TABLE ket_qua_kiem_thu (
    stt               INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doi_tuong         VARCHAR(80)  NOT NULL,
    loai_ca           VARCHAR(45)  NOT NULL,
    lenh_thuc_thi     TEXT         NOT NULL,
    ket_qua_mong_doi  TEXT         NOT NULL,
    ket_qua_thuc_te   TEXT,
    danh_gia          VARCHAR(10),
    thoi_diem_chay    TIMESTAMP DEFAULT NOW()
);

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
