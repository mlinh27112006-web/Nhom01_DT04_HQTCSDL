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

CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$Hợp lệ$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT003','LHP111',NULL,NULL)$q$,
  $q$Có 1 đăng ký$q$, $q$1$q$, $q$SELECT count(*)::text FROM dang_ky_hoc WHERE mssv='24CT003' AND ma_lhp='LHP111' AND trang_thai='DA_DANG_KY'$q$, NULL);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$B1: bảo lưu$q$,
  $q$CALL sp_dang_ky_hoc_phan('22VAN002','LHP111',NULL,NULL)$q$,
  $q$SV_KHONG_HOP_LE$q$, $q$%[SV_KHONG_HOP_LE]%$q$, NULL, NULL);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$B1: đã đạt môn$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT003','LHP102',NULL,NULL)$q$,
  $q$DA_DAT_MON$q$, $q$%[DA_DAT_MON]%$q$, NULL, NULL);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$B2: thiếu học phần trước$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT003','LHP105',NULL,NULL)$q$,
  $q$Thiếu IT2002$q$, $q$%[THIEU_HOC_PHAN_TRUOC]%IT2002%$q$, NULL, NULL);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$B3: trùng lịch$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT003','LHP114',NULL,NULL)$q$,
  $q$TRUNG_LICH_HOC$q$, $q$%[TRUNG_LICH_HOC]%$q$, NULL, $q$CALL sp_dang_ky_hoc_phan('24CT003','LHP111',NULL,NULL)$q$);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$B4: hết sĩ số$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT003','LHP119',NULL,NULL)$q$,
  $q$HET_SI_SO$q$, $q$%[HET_SI_SO]%$q$, NULL, NULL);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$R13: vượt tín chỉ$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT024','LHP112',NULL,NULL)$q$,
  $q$VUOT_TIN_CHI$q$, $q$%[VUOT_TIN_CHI]%$q$, NULL, $q$UPDATE mon_hoc SET so_tin_chi=23 WHERE ma_mh='LY1001'$q$);
CALL kt($q$sp_dang_ky_hoc_phan$q$, $q$Hợp lệ: khôi phục đăng ký đã hủy$q$,
  $q$CALL sp_dang_ky_hoc_phan('24CT024','LHP111',NULL,NULL)$q$,
  $q$Đăng ký lại được$q$, $q$1$q$, $q$SELECT count(*)::text FROM dang_ky_hoc WHERE mssv='24CT024' AND ma_lhp='LHP111' AND trang_thai='DA_DANG_KY'$q$, $q$CALL sp_huy_dang_ky_hoc_phan('24CT024','LHP111',NULL)$q$);
CALL kt($q$sp_huy_dang_ky_hoc_phan$q$, $q$Hợp lệ$q$,
  $q$CALL sp_huy_dang_ky_hoc_phan('24CT024','LHP111',NULL)$q$,
  $q$Sĩ số còn 1$q$, $q$1$q$, $q$SELECT si_so_hien_tai::text FROM lop_hoc_phan WHERE ma_lhp='LHP111'$q$, NULL);
CALL kt($q$sp_huy_dang_ky_hoc_phan$q$, $q$Vi phạm: không có đăng ký$q$,
  $q$CALL sp_huy_dang_ky_hoc_phan('24CT003','LHP111',NULL)$q$,
  $q$KHONG_TIM_THAY$q$, $q$%[KHONG_TIM_THAY]%$q$, NULL, NULL);
CALL kt($q$sp_huy_dang_ky_hoc_phan$q$, $q$Vi phạm: quá hạn$q$,
  $q$CALL sp_huy_dang_ky_hoc_phan('24CT024','LHP111',NULL)$q$,
  $q$QUA_HAN_HUY$q$, $q$%[QUA_HAN_HUY]%$q$, NULL, $q$UPDATE hoc_ky SET ngay_bat_dau=CURRENT_DATE-10, han_huy_dang_ky=CURRENT_DATE-1 WHERE ma_hk='2026-1'$q$);
CALL kt($q$sp_mo_lop_hoc_phan_hang_loat$q$, $q$Hợp lệ (dùng DEFAULT)$q$,
  $q$CALL sp_mo_lop_hoc_phan_hang_loat('2026-1',ARRAY['IT1001','IT1002'])$q$,
  $q$22 lớp$q$, $q$22$q$, $q$SELECT count(*)::text FROM lop_hoc_phan WHERE ma_hk='2026-1'$q$, NULL);
CALL kt($q$sp_mo_lop_hoc_phan_hang_loat$q$, $q$Vi phạm: học kỳ đã kết thúc$q$,
  $q$CALL sp_mo_lop_hoc_phan_hang_loat('2025-1',ARRAY['IT1001'])$q$,
  $q$HOC_KY_KHONG_HOP_LE$q$, $q$%[HOC_KY_KHONG_HOP_LE]%$q$, NULL, NULL);
CALL kt($q$sp_mo_lop_hoc_phan_hang_loat$q$, $q$Vi phạm: một môn sai thì không tạo lớp nào$q$,
  $q$CALL sp_mo_lop_hoc_phan_hang_loat('2026-1',ARRAY['IT1001','XXX'])$q$,
  $q$MON_KHONG_TON_TAI$q$, $q$%[MON_KHONG_TON_TAI]%$q$, NULL, NULL);
CALL kt($q$fn_tinh_tong_tin_chi_hk$q$, $q$Hợp lệ$q$,
  $q$SELECT 1$q$,
  $q$3 tín chỉ$q$, $q$3$q$, $q$SELECT fn_tinh_tong_tin_chi_hk('24CT024','2026-1')::text$q$, NULL);
CALL kt($q$fn_tinh_tong_tin_chi_hk$q$, $q$Vi phạm: SV không tồn tại$q$,
  $q$SELECT fn_tinh_tong_tin_chi_hk('XXX','2026-1')$q$,
  $q$SV_KHONG_TON_TAI$q$, $q$%[SV_KHONG_TON_TAI]%$q$, NULL, NULL);
CALL kt($q$fn_kiem_tra_giao_tiet$q$, $q$Hợp lệ: giao nhau$q$,
  $q$SELECT 1$q$,
  $q$true$q$, $q$true$q$, $q$SELECT coalesce(fn_kiem_tra_giao_tiet(1,3,3,5)::text,'null')$q$, NULL);
CALL kt($q$fn_kiem_tra_giao_tiet$q$, $q$Rời nhau$q$,
  $q$SELECT 1$q$,
  $q$false$q$, $q$false$q$, $q$SELECT coalesce(fn_kiem_tra_giao_tiet(1,2,3,4)::text,'null')$q$, NULL);
CALL kt($q$fn_kiem_tra_giao_tiet$q$, $q$Không hợp lệ: NULL$q$,
  $q$SELECT 1$q$,
  $q$null$q$, $q$null$q$, $q$SELECT coalesce(fn_kiem_tra_giao_tiet(NULL,2,3,4)::text,'null')$q$, NULL);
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
CALL kt($q$trg_before_upd_lop_hp$q$, $q$Hợp lệ: tăng sĩ số$q$,
  $q$UPDATE lop_hoc_phan SET si_so_toi_da=5 WHERE ma_lhp='LHP119'$q$,
  $q$Thành công$q$, $q$Thành công$q$, NULL, NULL);
CALL kt($q$trg_before_upd_lop_hp$q$, $q$Vi phạm: giảm dưới sĩ số$q$,
  $q$UPDATE lop_hoc_phan SET si_so_toi_da=1 WHERE ma_lhp='LHP119'$q$,
  $q$R12$q$, $q$%[R12]%$q$, NULL, NULL);
CALL kt($q$trg_before_upd_lop_hp$q$, $q$Vi phạm: đổi môn$q$,
  $q$UPDATE lop_hoc_phan SET ma_mh='IT1001' WHERE ma_lhp='LHP119'$q$,
  $q$R12$q$, $q$%[R12]%$q$, NULL, NULL);

CALL kt($q$trg_before_ins_dang_ky$q$, $q$R10: DELETE quá hạn$q$,
  $q$DELETE FROM dang_ky_hoc WHERE mssv='24CT024' AND ma_lhp='LHP111'$q$,
  $q$R10$q$, $q$%[R10]%$q$, NULL, $q$UPDATE hoc_ky SET ngay_bat_dau=CURRENT_DATE-10, han_huy_dang_ky=CURRENT_DATE-1 WHERE ma_hk='2026-1'$q$);

SELECT danh_gia, count(*) FROM ket_qua_kiem_thu GROUP BY danh_gia;
SELECT stt, doi_tuong, loai_ca, thuc_te, danh_gia FROM ket_qua_kiem_thu ORDER BY stt;
