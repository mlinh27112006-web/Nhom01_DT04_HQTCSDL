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

CALL kt($q$sp_mo_lop_hoc_phan_hang_loat$q$, $q$Hợp lệ (dùng DEFAULT)$q$,
  $q$CALL sp_mo_lop_hoc_phan_hang_loat('2026-1',ARRAY['IT1001','IT1002'])$q$,
  $q$22 lớp$q$, $q$22$q$, $q$SELECT count(*)::text FROM lop_hoc_phan WHERE ma_hk='2026-1'$q$, NULL);
CALL kt($q$sp_mo_lop_hoc_phan_hang_loat$q$, $q$Vi phạm: học kỳ đã kết thúc$q$,
  $q$CALL sp_mo_lop_hoc_phan_hang_loat('2025-1',ARRAY['IT1001'])$q$,
  $q$HOC_KY_KHONG_HOP_LE$q$, $q$%[HOC_KY_KHONG_HOP_LE]%$q$, NULL, NULL);
CALL kt($q$sp_mo_lop_hoc_phan_hang_loat$q$, $q$Vi phạm: một môn sai thì không tạo lớp nào$q$,
  $q$CALL sp_mo_lop_hoc_phan_hang_loat('2026-1',ARRAY['IT1001','XXX'])$q$,
  $q$MON_KHONG_TON_TAI$q$, $q$%[MON_KHONG_TON_TAI]%$q$, NULL, NULL);
CALL kt($q$fn_kiem_tra_giao_tiet$q$, $q$Hợp lệ: giao nhau$q$,
  $q$SELECT 1$q$,
  $q$true$q$, $q$true$q$, $q$SELECT coalesce(fn_kiem_tra_giao_tiet(1,3,3,5)::text,'null')$q$, NULL);
CALL kt($q$fn_kiem_tra_giao_tiet$q$, $q$Rời nhau$q$,
  $q$SELECT 1$q$,
  $q$false$q$, $q$false$q$, $q$SELECT coalesce(fn_kiem_tra_giao_tiet(1,2,3,4)::text,'null')$q$, NULL);
CALL kt($q$fn_kiem_tra_giao_tiet$q$, $q$Không hợp lệ: NULL$q$,
  $q$SELECT 1$q$,
  $q$null$q$, $q$null$q$, $q$SELECT coalesce(fn_kiem_tra_giao_tiet(NULL,2,3,4)::text,'null')$q$, NULL);

SELECT stt, doi_tuong, loai_ca, thuc_te, danh_gia FROM ket_qua_kiem_thu ORDER BY stt;
