-- =====================================================================
-- 04_procedures.sql  |  3 Thu tuc luu tru (CLO2 - Trong tam DT04)
-- Thu tuc 1 (sp_dang_ky_hoc_phan)        : Thanh vien 1 (Vo Thi Thanh Ngan)
-- Thu tuc 2 (sp_huy_dang_ky_hoc_phan)    : Thanh vien 2
-- Thu tuc 3 (sp_mo_lop_hoc_phan_hang_loat): Thanh vien 3
-- =====================================================================

-- ---------------------------------------------------------------------
-- THỦ TỤC 1: sp_dang_ky_hoc_phan (Trọng tâm Đề tài 04 - 4 bước kiểm tra)
-- ---------------------------------------------------------------------
-- Tac gia: Võ Thị Thanh Ngân
CREATE OR REPLACE PROCEDURE sp_dang_ky_hoc_phan(
    IN  p_ma_sv     VARCHAR(12),
    IN  p_ma_lhp    VARCHAR(15),
    OUT p_ma_dk     INT,
    OUT p_thong_bao TEXT,
    IN  p_ghi_chu   VARCHAR(200) DEFAULT 'Đăng ký trực tuyến'
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_sv_trang_thai   VARCHAR(20);
    v_ma_hp           VARCHAR(12);
    v_ten_hp          VARCHAR(150);
    v_ma_hk           VARCHAR(10);
    v_lhp_trang_thai  VARCHAR(20);
    v_hk_trang_thai   VARCHAR(20);
    v_ds_thieu_tq     TEXT;
    v_lhp_trung       VARCHAR(15);
    v_thu_trung       SMALLINT;
    v_tiet_bd_trung   SMALLINT;
    v_tiet_kt_trung   SMALLINT;
    v_si_so_hien_tai  INT;
    v_si_so_toi_da    INT;
    v_ma_dk_cu        INT;
    v_so_tin_chi      SMALLINT;
    c_tin_chi_toi_da  CONSTANT INT := 25;   -- Quy tac R13
BEGIN
    -- BUOC 0 (sua loi dong thoi): tuan tu hoa moi yeu cau dang ky cua CUNG mot sinh vien,
    -- de kiem tra trung lich o Buoc 3 luon thay du lieu da commit cua phien khac.
    PERFORM pg_advisory_xact_lock(hashtext('dk_sv:' || COALESCE(p_ma_sv, '')));

    -- BUOC 1: Kiem tra dieu kien tinh: SV, lop, hoc ky & trung mon (R4, R5, R6)
    SELECT trang_thai INTO v_sv_trang_thai
    FROM sinh_vien
    WHERE ma_sv = p_ma_sv;

    IF NOT FOUND OR v_sv_trang_thai <> 'DANG_HOC' THEN
        RAISE EXCEPTION 'LỖI BƯỚC 1 [SV_KHONG_HOP_LE]: Sinh viên "%" không tồn tại hoặc không ở trạng thái DANG_HOC (hiện tại: %).',
            p_ma_sv, COALESCE(v_sv_trang_thai, 'KHÔNG TỒN TẠI')
            USING ERRCODE = 'U0001';
    END IF;

    SELECT lhp.ma_hp, hp.ten_hp, lhp.ma_hk, lhp.trang_thai, hk.trang_thai, hp.so_tin_chi
    INTO v_ma_hp, v_ten_hp, v_ma_hk, v_lhp_trang_thai, v_hk_trang_thai, v_so_tin_chi
    FROM lop_hoc_phan lhp
    JOIN hoc_phan hp ON lhp.ma_hp = hp.ma_hp
    JOIN hoc_ky hk   ON lhp.ma_hk = hk.ma_hk
    WHERE lhp.ma_lhp = p_ma_lhp;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'LỖI BƯỚC 1 [LHP_KHONG_TON_TAI]: Lớp học phần "%" không tồn tại.', p_ma_lhp
            USING ERRCODE = 'U0001';
    END IF;

    IF v_hk_trang_thai <> 'DANG_MO' OR v_lhp_trang_thai <> 'DANG_MO' THEN
        RAISE EXCEPTION 'LỖI BƯỚC 1 [LOP_HOAC_HK_DONG]: Học kỳ "%" (%) hoặc lớp "%" (%) không ở trạng thái DANG_MO.',
            v_ma_hk, v_hk_trang_thai, p_ma_lhp, v_lhp_trang_thai
            USING ERRCODE = 'U0001';
    END IF;

    -- Kiem tra sinh vien da hoan thanh dat hoc phan nay truoc day chua (R6)
    IF EXISTS (
        SELECT 1
        FROM dang_ky_hoc_phan dk
        JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
        WHERE dk.ma_sv = p_ma_sv
          AND lhp.ma_hp = v_ma_hp
          AND dk.trang_thai = 'DA_DAT'
    ) THEN
        RAISE EXCEPTION 'LỖI BƯỚC 1 [DA_DAT_MON]: Sinh viên "%" đã hoàn thành đạt học phần "%" (%) trước đó.',
            p_ma_sv, v_ma_hp, v_ten_hp
            USING ERRCODE = 'U0001';
    END IF;

    -- Kiem tra sinh vien da dang ky nhom lop khac cua cung hoc phan trong hoc ky chua (R6)
    IF EXISTS (
        SELECT 1
        FROM dang_ky_hoc_phan dk
        JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
        WHERE dk.ma_sv = p_ma_sv
          AND lhp.ma_hp = v_ma_hp
          AND lhp.ma_hk = v_ma_hk
          AND dk.trang_thai = 'DA_DANG_KY'
    ) THEN
        RAISE EXCEPTION 'LỖI BƯỚC 1 [DA_DANG_KY_MON]: Sinh viên "%" đã đăng ký học phần "%" trong học kỳ "%".',
            p_ma_sv, v_ma_hp, v_ma_hk
            USING ERRCODE = 'U0001';
    END IF;

    -- Quy tac R13: tong tin chi trong hoc ky (dang ky + da dat) khong vuot muc toi da
    IF fn_tinh_tong_tin_chi_hk(p_ma_sv, v_ma_hk) + v_so_tin_chi > c_tin_chi_toi_da THEN
        RAISE EXCEPTION 'LỖI BƯỚC 1 [VUOT_TIN_CHI]: Sinh viên "%" sẽ có % tín chỉ trong học kỳ "%" (tối đa %).',
            p_ma_sv, fn_tinh_tong_tin_chi_hk(p_ma_sv, v_ma_hk) + v_so_tin_chi, v_ma_hk, c_tin_chi_toi_da
            USING ERRCODE = 'U0005';
    END IF;

    -- BUOC 2: Kiem tra dieu kien hoc phan hoc truoc bat buoc (R7)
    SELECT STRING_AGG(hp_tq.ma_hp || ' (' || hp_tq.ten_hp || ')', ', ' ORDER BY hp_tq.ma_hp)
    INTO v_ds_thieu_tq
    FROM hoc_phan_truoc hpt
    JOIN hoc_phan hp_tq ON hpt.ma_hp_truoc = hp_tq.ma_hp
    WHERE hpt.ma_hp = v_ma_hp
      AND hpt.bat_buoc_dat = TRUE
      AND NOT EXISTS (
          SELECT 1
          FROM dang_ky_hoc_phan dk
          JOIN lop_hoc_phan lhp ON dk.ma_lhp = lhp.ma_lhp
          WHERE dk.ma_sv = p_ma_sv
            AND lhp.ma_hp = hpt.ma_hp_truoc
            AND dk.trang_thai = 'DA_DAT'
      );

    IF v_ds_thieu_tq IS NOT NULL THEN
        RAISE EXCEPTION 'LỖI BƯỚC 2 [THIEU_HOC_PHAN_TRUOC]: Sinh viên "%" chưa đạt các học phần học trước của "%": %.',
            p_ma_sv, v_ma_hp, v_ds_thieu_tq
            USING ERRCODE = 'U0002';
    END IF;

    -- BUOC 3: Kiem tra trung lich hoc trong cung hoc ky (R8)
    SELECT lhp_dk.ma_lhp, lh_moi.thu_trong_tuan, lh_moi.tiet_bat_dau, lh_moi.tiet_ket_thuc
    INTO v_lhp_trung, v_thu_trung, v_tiet_bd_trung, v_tiet_kt_trung
    FROM lich_hoc lh_moi
    JOIN lich_hoc lh_cu      ON lh_moi.thu_trong_tuan = lh_cu.thu_trong_tuan
    JOIN lop_hoc_phan lhp_dk ON lh_cu.ma_lhp = lhp_dk.ma_lhp
    JOIN dang_ky_hoc_phan dk ON dk.ma_lhp = lhp_dk.ma_lhp
    WHERE lh_moi.ma_lhp = p_ma_lhp
      AND dk.ma_sv = p_ma_sv
      AND lhp_dk.ma_hk = v_ma_hk
      AND dk.trang_thai = 'DA_DANG_KY'
      AND fn_kiem_tra_giao_tiet(lh_moi.tiet_bat_dau, lh_moi.tiet_ket_thuc,
                                lh_cu.tiet_bat_dau,  lh_cu.tiet_ket_thuc)   -- ham CLO3, R8
    LIMIT 1;

    IF FOUND THEN
        RAISE EXCEPTION 'LỖI BƯỚC 3 [TRUNG_LICH_HOC]: Lớp "%" bị trùng lịch với lớp "%" đã đăng ký (Thứ %, tiết %-%).',
            p_ma_lhp, v_lhp_trung, v_thu_trung, v_tiet_bd_trung, v_tiet_kt_trung
            USING ERRCODE = 'U0003';
    END IF;

    -- BUOC 4: Khoa dong lop hoc phan (FOR UPDATE) & kiem tra si so (R9)
    SELECT si_so_hien_tai, si_so_toi_da
    INTO v_si_so_hien_tai, v_si_so_toi_da
    FROM lop_hoc_phan
    WHERE ma_lhp = p_ma_lhp
    FOR UPDATE;

    IF v_si_so_hien_tai >= v_si_so_toi_da THEN
        RAISE EXCEPTION 'LỖI BƯỚC 4 [HET_SI_SO]: Lớp học phần "%" đã đủ sĩ số tối đa (%/%).',
            p_ma_lhp, v_si_so_hien_tai, v_si_so_toi_da
            USING ERRCODE = 'U0004';
    END IF;

    -- Khoi phuc ban ghi neu sinh vien tung huy chinh lop nay (tranh loi UNIQUE)
    SELECT ma_dk INTO v_ma_dk_cu
    FROM dang_ky_hoc_phan
    WHERE ma_sv = p_ma_sv
      AND ma_lhp = p_ma_lhp
      AND trang_thai = 'DA_HUY'
    FOR UPDATE;

    IF FOUND THEN
        UPDATE dang_ky_hoc_phan
        SET trang_thai   = 'DA_DANG_KY',
            thoi_gian_dk = NOW(),
            ghi_chu      = p_ghi_chu
        WHERE ma_dk = v_ma_dk_cu
        RETURNING ma_dk INTO p_ma_dk;
    ELSE
        INSERT INTO dang_ky_hoc_phan (ma_sv, ma_lhp, trang_thai, ghi_chu)
        VALUES (p_ma_sv, p_ma_lhp, 'DA_DANG_KY', p_ghi_chu)
        RETURNING ma_dk INTO p_ma_dk;
    END IF;

    -- Si so duoc dong bo boi trigger trg_after_ins_upd_del_dang_ky (R11).

    p_thong_bao := FORMAT('Đăng ký thành công lớp %s (%s - %s) cho sinh viên %s (Mã ĐK: %s).',
                          p_ma_lhp, v_ma_hp, v_ten_hp, p_ma_sv, p_ma_dk);

EXCEPTION
    -- Chi bat loi rang buoc CSDL; loi nghiep vu U000x di thang ra ngoai (giu nguyen SQLSTATE).
    WHEN unique_violation THEN
        RAISE EXCEPTION 'LỖI RÀNG BUỘC [TRUNG_KHOA_DUY_NHAT]: Sinh viên "%" đã có bản ghi đăng ký lớp "%".',
            p_ma_sv, p_ma_lhp USING ERRCODE = 'unique_violation';
    WHEN check_violation THEN
        RAISE EXCEPTION 'LỖI RÀNG BUỘC [VI_PHAM_CHECK]: Dữ liệu đăng ký lớp "%" vi phạm ràng buộc miền giá trị.',
            p_ma_lhp USING ERRCODE = 'check_violation';
END;
$$;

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
