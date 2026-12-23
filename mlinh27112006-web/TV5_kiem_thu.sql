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

CALL kt($q$trg_before_ins_dang_ky$q$, $q$Hợp lệ: INSERT trực tiếp$q$,
  $q$INSERT INTO dang_ky_hoc(mssv,ma_mh,ma_hk,ma_lhp) SELECT '24CT003',ma_mh,ma_hk,ma_lhp FROM lop_hoc_phan WHERE ma_lhp='LHP111'$q$,
  $q$Chèn được$q$, $q$1$q$, $q$SELECT count(*)::text FROM dang_ky_hoc WHERE mssv='24CT003' AND ma_lhp='LHP111' AND trang_thai='DA_DANG_KY'$q$, NULL);
CALL kt($q$trg_before_ins_dang_ky$q$, $q$R7: INSERT thiếu học phần trước$q$,
  $q$INSERT INTO dang_ky_hoc(mssv,ma_mh,ma_hk,ma_lhp) SELECT '24CT003',ma_mh,ma_hk,ma_lhp FROM lop_hoc_phan WHERE ma_lhp='LHP105'$q$,
  $q$R7$q$, $q$%[R7]%$q$, NULL, NULL);
CALL kt($q$trg_before_ins_dang_ky$q$, $q$R6: INSERT môn đã đạt$q$,
  $q$INSERT INTO dang_ky_hoc(mssv,ma_mh,ma_hk,ma_lhp) SELECT '24CT003',ma_mh,ma_hk,ma_lhp FROM lop_hoc_phan WHERE ma_lhp='LHP102'$q$,
  $q$R6$q$, $q$%[R6]%$q$, NULL, NULL);
CALL kt($q$trg_before_ins_dang_ky$q$, $q$R9: INSERT lớp đầy$q$,
  $q$INSERT INTO dang_ky_hoc(mssv,ma_mh,ma_hk,ma_lhp) SELECT '24CT003',ma_mh,ma_hk,ma_lhp FROM lop_hoc_phan WHERE ma_lhp='LHP119'$q$,
  $q$R9$q$, $q$%[R9]%$q$, NULL, NULL);
CALL kt($q$trg_before_ins_dang_ky$q$, $q$R8: UPDATE khôi phục gây trùng lịch$q$,
  $q$UPDATE dang_ky_hoc SET trang_thai='DA_DANG_KY' WHERE mssv='24CT024' AND ma_lhp='LHP111'$q$,
  $q$R8$q$, $q$%[R8]%$q$, NULL, $q$DO $d$ BEGIN UPDATE dang_ky_hoc SET trang_thai='DA_HUY' WHERE mssv='24CT024' AND ma_lhp='LHP111'; INSERT INTO dang_ky_hoc(mssv,ma_mh,ma_hk,ma_lhp) SELECT '24CT024',ma_mh,ma_hk,ma_lhp FROM lop_hoc_phan WHERE ma_lhp='LHP114'; END $d$$q$);
CALL kt($q$trg_before_ins_dang_ky$q$, $q$R10: UPDATE hủy quá hạn$q$,
  $q$UPDATE dang_ky_hoc SET trang_thai='DA_HUY' WHERE mssv='24CT024' AND ma_lhp='LHP111'$q$,
  $q$R10$q$, $q$%[R10]%$q$, NULL, $q$UPDATE hoc_ky SET ngay_bat_dau=CURRENT_DATE-10, han_huy_dang_ky=CURRENT_DATE-1 WHERE ma_hk='2026-1'$q$);
CALL kt($q$trg_after_ins_upd_del_dang_ky$q$, $q$Hợp lệ: DELETE giảm sĩ số$q$,
  $q$DELETE FROM dang_ky_hoc WHERE mssv='24CT024' AND ma_lhp='LHP111'$q$,
  $q$Còn 1$q$, $q$1$q$, $q$SELECT si_so_hien_tai::text FROM lop_hoc_phan WHERE ma_lhp='LHP111'$q$, NULL);
CALL kt($q$trg_after_ins_upd_del_dang_ky$q$, $q$Hợp lệ: UPDATE đổi lớp$q$,
  $q$UPDATE dang_ky_hoc SET ma_lhp='LHP112', ma_mh='HH1001' WHERE mssv='24CT024' AND ma_lhp='LHP111'$q$,
  $q$LHP111=1, LHP112=2$q$, $q$1,2$q$, $q$SELECT string_agg(si_so_hien_tai::text, ',' ORDER BY ma_lhp) FROM lop_hoc_phan WHERE ma_lhp IN ('LHP111','LHP112')$q$, NULL);
CALL kt($q$trg_after_ins_upd_del_dang_ky$q$, $q$Vi phạm: INSERT làm vượt sĩ số (khi tắt trigger BEFORE)$q$,
  $q$INSERT INTO dang_ky_hoc(mssv,ma_mh,ma_hk,ma_lhp) SELECT '24CT003',ma_mh,ma_hk,ma_lhp FROM lop_hoc_phan WHERE ma_lhp='LHP119'$q$,
  $q$SI_SO$q$, $q$%[SI_SO]%$q$, NULL, $q$ALTER TABLE dang_ky_hoc DISABLE TRIGGER trg_before_ins_dang_ky$q$);

SELECT stt, doi_tuong, loai_ca, thuc_te, danh_gia FROM ket_qua_kiem_thu ORDER BY stt;
