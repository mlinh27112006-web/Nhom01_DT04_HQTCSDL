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

CALL kt($q$trg_before_upd_lop_hp$q$, $q$Hợp lệ: tăng sĩ số$q$,
  $q$UPDATE lop_hoc_phan SET si_so_toi_da=5 WHERE ma_lhp='LHP119'$q$,
  $q$Thành công$q$, $q$Thành công$q$, NULL, NULL);
CALL kt($q$trg_before_upd_lop_hp$q$, $q$Vi phạm: giảm dưới sĩ số$q$,
  $q$UPDATE lop_hoc_phan SET si_so_toi_da=1 WHERE ma_lhp='LHP119'$q$,
  $q$R12$q$, $q$%[R12]%$q$, NULL, NULL);
CALL kt($q$trg_before_upd_lop_hp$q$, $q$Vi phạm: đổi môn$q$,
  $q$UPDATE lop_hoc_phan SET ma_mh='IT1001' WHERE ma_lhp='LHP119'$q$,
  $q$R12$q$, $q$%[R12]%$q$, NULL, NULL);

SELECT stt, doi_tuong, loai_ca, thuc_te, danh_gia FROM ket_qua_kiem_thu ORDER BY stt;
