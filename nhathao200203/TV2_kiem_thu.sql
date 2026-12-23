-- Chay sau khi da nap src/01..06
-- 07_tests.sql | Moi ca chay trong giao dich con roi hoan tac, khong doi du lieu goc
DROP TABLE IF EXISTS ket_qua_kiem_thu;
CREATE TABLE ket_qua_kiem_thu (stt INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, doi_tuong TEXT, loai_ca TEXT,
  lenh TEXT, mong_doi TEXT, thuc_te TEXT, danh_gia TEXT);

CREATE OR REPLACE PROCEDURE kt(p_doi_tuong TEXT, p_loai TEXT, p_lenh TEXT, p_mong_doi TEXT, p_mau TEXT,
  p_kiem TEXT DEFAULT NULL, p_chuan_bi TEXT DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE v TEXT;
BEGIN
  BEGIN
    IF p_chuan_bi IS NOT NULL THEN EXECUTE p_chuan_bi; END IF;
    EXECUTE p_lenh;
    IF p_kiem IS NULL THEN v := 'Thành công'; ELSE EXECUTE p_kiem INTO v; END IF;
    RAISE EXCEPTION USING ERRCODE='RB001';
  EXCEPTION
    WHEN SQLSTATE 'RB001' THEN NULL;
    WHEN OTHERS THEN v := SQLERRM;
  END;
  INSERT INTO ket_qua_kiem_thu (doi_tuong,loai_ca,lenh,mong_doi,thuc_te,danh_gia)
  VALUES (p_doi_tuong,p_loai,p_lenh,p_mong_doi,v, CASE WHEN v LIKE p_mau THEN 'ĐẠT' ELSE 'KHÔNG ĐẠT' END);
END $$;

CALL kt($q$sp_huy_dang_ky_hoc_phan$q$, $q$Hợp lệ$q$,
  $q$CALL sp_huy_dang_ky_hoc_phan('24CT024','LHP111',NULL)$q$,
  $q$Sĩ số còn 1$q$, $q$1$q$, $q$SELECT si_so_hien_tai::text FROM lop_hoc_phan WHERE ma_lhp='LHP111'$q$, NULL);
CALL kt($q$sp_huy_dang_ky_hoc_phan$q$, $q$Vi phạm: không có đăng ký$q$,
  $q$CALL sp_huy_dang_ky_hoc_phan('24CT003','LHP111',NULL)$q$,
  $q$KHONG_TIM_THAY$q$, $q$%[KHONG_TIM_THAY]%$q$, NULL, NULL);
CALL kt($q$sp_huy_dang_ky_hoc_phan$q$, $q$Vi phạm: quá hạn$q$,
  $q$CALL sp_huy_dang_ky_hoc_phan('24CT024','LHP111',NULL)$q$,
  $q$QUA_HAN_HUY$q$, $q$%[QUA_HAN_HUY]%$q$, NULL, $q$UPDATE hoc_ky SET ngay_bat_dau=CURRENT_DATE-10, han_huy_dang_ky=CURRENT_DATE-1 WHERE ma_hk='2026-1'$q$);
CALL kt($q$fn_tinh_tong_tin_chi_hk$q$, $q$Hợp lệ$q$,
  $q$SELECT 1$q$,
  $q$3 tín chỉ$q$, $q$3$q$, $q$SELECT fn_tinh_tong_tin_chi_hk('24CT024','2026-1')::text$q$, NULL);
CALL kt($q$fn_tinh_tong_tin_chi_hk$q$, $q$Vi phạm: SV không tồn tại$q$,
  $q$SELECT fn_tinh_tong_tin_chi_hk('XXX','2026-1')$q$,
  $q$SV_KHONG_TON_TAI$q$, $q$%[SV_KHONG_TON_TAI]%$q$, NULL, NULL);

SELECT stt, doi_tuong, loai_ca, thuc_te, danh_gia FROM ket_qua_kiem_thu ORDER BY stt;
