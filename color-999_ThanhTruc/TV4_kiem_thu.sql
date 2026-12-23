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

CALL kt($q$fn_kiem_tra_trung_lich$q$, $q$Hợp lệ: có trùng$q$,
  $q$SELECT 1$q$,
  $q$true$q$, $q$true$q$, $q$SELECT fn_kiem_tra_trung_lich('24CT024','LHP114')::text$q$, NULL);
CALL kt($q$fn_kiem_tra_trung_lich$q$, $q$Vi phạm: lớp không tồn tại$q$,
  $q$SELECT fn_kiem_tra_trung_lich('24CT024','XXX')$q$,
  $q$LHP_KHONG_TON_TAI$q$, $q$%[LHP_KHONG_TON_TAI]%$q$, NULL, NULL);
CALL kt($q$fn_goi_y_lop_hoc_phan$q$, $q$Hợp lệ: không gợi ý lớp đầy/thiếu tiên quyết$q$,
  $q$SELECT 1$q$,
  $q$0 dòng sai$q$, $q$0$q$, $q$SELECT count(*)::text FROM fn_goi_y_lop_hoc_phan('24CT003','2026-1') WHERE ma_lhp IN ('LHP105','LHP119','LHP120','LHP102')$q$, NULL);
CALL kt($q$fn_goi_y_lop_hoc_phan$q$, $q$Vi phạm: SV bảo lưu$q$,
  $q$SELECT * FROM fn_goi_y_lop_hoc_phan('22VAN002','2026-1')$q$,
  $q$SV_KHONG_HOP_LE$q$, $q$%[SV_KHONG_HOP_LE]%$q$, NULL, NULL);

SELECT stt, doi_tuong, loai_ca, thuc_te, danh_gia FROM ket_qua_kiem_thu ORDER BY stt;
