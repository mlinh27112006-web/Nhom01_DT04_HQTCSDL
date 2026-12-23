-- 02_data.sql | Du lieu goc tu 9 tep CSV cua hoc phan + du lieu GIA LAP bo sung cho du quy mo
-- Tac gia: Thái Nguyên An
BEGIN;
-- ===== 1. DU LIEU TU CSV =====
INSERT INTO khoa (ma_khoa,ten_khoa,dien_thoai) VALUES
 ('TOANTIN','Khoa Toán - Tin','0236.3811111'),
 ('LYHOA','Khoa Lý - Hoá','0236.3822222'),
 ('SINHMTNN','Khoa Sinh - Môi trường - Nông nghiệp','0236.3833333'),
 ('NVTT','Khoa Ngữ Văn - Truyền thông','0236.3844444'),
 ('SDCT','Khoa Sử - Địa - Chính trị','0236.3855555'),
 ('TLGDCTXH','Khoa Tâm lý - Giáo dục - Công tác xã hội','0236.3866666'),
 ('GDTHMN','Khoa Giáo dục Tiểu học - Mầm non','0236.3877777'),
 ('GDNTTC','Khoa Giáo dục Nghệ thuật - Thể chất','0236.3888888');
INSERT INTO nganh (ma_nganh,ten_nganh,ma_khoa) VALUES
 ('7140209','Sư phạm Toán học','TOANTIN'),
 ('7140210','Sư phạm Tin học','TOANTIN'),
 ('7480201','Công nghệ thông tin','TOANTIN'),
 ('7140211','Sư phạm Vật lý','LYHOA'),
 ('7140212','Sư phạm Hoá học','LYHOA'),
 ('7140213','Sư phạm Sinh học','SINHMTNN'),
 ('7850101','Quản lý Tài nguyên và Môi trường','SINHMTNN'),
 ('7420201','Công nghệ Sinh học','SINHMTNN'),
 ('7140217','Sư phạm Ngữ văn','NVTT'),
 ('7229030','Văn học','NVTT'),
 ('7320101','Báo chí','NVTT'),
 ('7140218','Sư phạm Lịch sử','SDCT'),
 ('7140219','Sư phạm Địa lý','SDCT'),
 ('7140205','Giáo dục Chính trị','SDCT'),
 ('7310403','Tâm lý học Giáo dục','TLGDCTXH'),
 ('7760101','Công tác Xã hội','TLGDCTXH'),
 ('7140101','Giáo dục học','TLGDCTXH'),
 ('7140202','Giáo dục Tiểu học','GDTHMN'),
 ('7140201','Giáo dục Mầm non','GDTHMN'),
 ('7140206','Giáo dục Thể chất','GDNTTC'),
 ('7140221','Sư phạm Âm nhạc','GDNTTC'),
 ('7140222','Sư phạm Mỹ thuật','GDNTTC');
INSERT INTO lop (ma_lop,ten_lop,khoa_hoc,ma_nganh) VALUES
 ('22SPT','22SPT','2022','7140209'),
 ('24CNTT1','24CNTT1','2024','7480201'),
 ('23SPLY','23SPLY','2023','7140211'),
 ('24SPHOA','24SPHOA','2024','7140212'),
 ('23SPSINH','23SPSINH','2023','7140213'),
 ('22SPVAN','22SPVAN','2022','7140217'),
 ('24BC','24BC','2024','7320101'),
 ('23SPSU','23SPSU','2023','7140218'),
 ('24CTXH','24CTXH','2024','7760101'),
 ('22GDTH','22GDTH','2022','7140202'),
 ('23GDMN','23GDMN','2023','7140201'),
 ('24GDTC','24GDTC','2024','7140206');
INSERT INTO giang_vien (ma_gv,ho_ten,hoc_vi,ma_khoa) VALUES
 ('GV01','Đoàn Duy Bình','TS.','TOANTIN'),
 ('GV02','Phạm Dương Thu Hằng','TS.','TOANTIN'),
 ('GV03','Trần Văn Bình','ThS.','LYHOA'),
 ('GV04','Lê Thị Hoa','TS.','LYHOA'),
 ('GV05','Nguyễn Văn Nam','ThS.','SINHMTNN'),
 ('GV06','Trần Thị Mai','TS.','NVTT'),
 ('GV07','Phạm Văn Long','ThS.','NVTT'),
 ('GV08','Ngô Thị Lan','TS.','SDCT'),
 ('GV09','Đặng Văn Hùng','ThS.','TLGDCTXH'),
 ('GV10','Võ Thị Thu','ThS.','GDTHMN'),
 ('GV11','Bùi Văn Sơn','TS.','GDTHMN'),
 ('GV12','Hồ Thị Nga','ThS.','GDNTTC');
INSERT INTO sinh_vien (mssv,ho_ten,ngay_sinh,gioi_tinh,noi_sinh,dia_chi,email,sdt,ma_lop,ngay_nhap_hoc,trang_thai) VALUES
 ('22SPT01','Lê Thị An','2004-03-12','Nữ','Đà Nẵng','Đà Nẵng','an.le22@student.ued.udn.vn','0905123001','22SPT','2022-09-05','Đang học'),
 ('22SPT02','Nguyễn Văn Bảo','2004-07-25','Nam','Quảng Nam','Quảng Nam','bao.nguyen22@student.ued.udn.vn','0905123002','22SPT','2022-09-05','Đang học'),
 ('24CT001','Trần Thị Cúc','2006-01-05','Nữ','Huế','Huế','cuc.tran24@student.ued.udn.vn','0905123003','24CNTT1','2024-09-05','Đang học'),
 ('24CT002','Phạm Văn Đức','2006-09-18','Nam','Đà Nẵng','Đà Nẵng','duc.pham24@student.ued.udn.vn','0905123004','24CNTT1','2024-09-05','Đang học'),
 ('23LY001','Hoàng Thị Em','2005-02-14','Nữ','Quảng Ngãi','Quảng Ngãi','em.hoang23@student.ued.udn.vn','0905123005','23SPLY','2023-09-05','Đang học'),
 ('23LY002','Vũ Văn Phúc','2005-06-30','Nam','Đà Nẵng','Đà Nẵng','phuc.vu23@student.ued.udn.vn','0905123006','23SPLY','2023-09-05','Đang học'),
 ('24HOA001','Đỗ Thị Giang','2006-04-22','Nữ','Huế','Huế','giang.do24@student.ued.udn.vn','0905123007','24SPHOA','2024-09-05','Đang học'),
 ('23SINH001','Bùi Văn Hải','2005-08-11','Nam','Quảng Nam','Quảng Nam','hai.bui23@student.ued.udn.vn','0905123008','23SPSINH','2023-09-05','Đang học'),
 ('23SINH002','Ngô Thị Kim','2005-05-09','Nữ','Đà Nẵng','Đà Nẵng','kim.ngo23@student.ued.udn.vn','0905123009','23SPSINH','2023-09-05','Đang học'),
 ('22VAN001','Lý Văn Minh','2004-11-03','Nam','Quảng Ngãi','Quảng Ngãi','minh.ly22@student.ued.udn.vn','0905123010','22SPVAN','2022-09-05','Đang học'),
 ('22VAN002','Trịnh Thị Nga','2004-12-19','Nữ','Đà Nẵng','Đà Nẵng','nga.trinh22@student.ued.udn.vn','0905123011','22SPVAN','2022-09-05','Bảo lưu'),
 ('24BC001','Phan Văn Quang','2006-03-27','Nam','Huế','Huế','quang.phan24@student.ued.udn.vn','0905123012','24BC','2024-09-05','Đang học'),
 ('23SU001','Đinh Thị Hồng','2005-10-08','Nữ','Đà Nẵng','Đà Nẵng','hong.dinh23@student.ued.udn.vn','0905123013','23SPSU','2023-09-05','Đang học'),
 ('23SU002','Trương Văn Sơn','2005-01-16','Nam','Quảng Nam','Quảng Nam','son.truong23@student.ued.udn.vn','0905123014','23SPSU','2023-09-05','Đang học'),
 ('24CTXH001','Lê Thị Thảo','2006-07-21','Nữ','Đà Nẵng','Đà Nẵng','thao.le24@student.ued.udn.vn','0905123015','24CTXH','2024-09-05','Đang học'),
 ('22TH001','Nguyễn Văn Tú','2004-09-14','Nam','Huế','Huế','tu.nguyen22@student.ued.udn.vn','0905123016','22GDTH','2022-09-05','Đang học'),
 ('22TH002','Phạm Thị Uyên','2004-02-27','Nữ','Đà Nẵng','Đà Nẵng','uyen.pham22@student.ued.udn.vn','0905123017','22GDTH','2022-09-05','Đang học'),
 ('23MN001','Võ Thị Xuân','2005-03-30','Nữ','Đà Nẵng','Đà Nẵng','xuan.vo23@student.ued.udn.vn','0905123018','23GDMN','2023-09-05','Đang học'),
 ('23MN002','Đặng Thị Yến','2005-06-06','Nữ','Huế','Huế','yen.dang23@student.ued.udn.vn','0905123019','23GDMN','2023-09-05','Đang học'),
 ('24TC001','Hồ Văn Tài','2006-05-15','Nam','Quảng Nam','Quảng Nam','tai.ho24@student.ued.udn.vn','0905123020','24GDTC','2024-09-05','Đang học');
INSERT INTO mon_hoc (ma_mh,ten_mh,so_tin_chi,ma_gv) VALUES
 ('TN1001','Giải tích 1','4','GV01'),
 ('TN1002','Đại số tuyến tính','3','GV01'),
 ('IT1001','Nhập môn Lập trình','3','GV02'),
 ('IT4283','Hệ quản trị Cơ sở dữ liệu','4','GV02'),
 ('LY1001','Vật lý đại cương','3','GV03'),
 ('HH1001','Hoá học đại cương','3','GV04'),
 ('SH1001','Sinh học đại cương','2','GV05'),
 ('MT1001','Quản lý Tài nguyên và Môi trường','3','GV05'),
 ('VH1001','Cơ sở Văn học Việt Nam','3','GV06'),
 ('BC1001','Nhập môn Báo chí','3','GV07'),
 ('SU1001','Lịch sử Việt Nam','3','GV08'),
 ('TL1001','Tâm lý học đại cương','3','GV09'),
 ('GD1001','Giáo dục học Tiểu học','2','GV10'),
 ('GD2001','Phương pháp Giáo dục Mầm non','2','GV11'),
 ('TC1001','Giáo dục Thể chất đại cương','2','GV12');

-- ===== 2. BO SUNG (GIA LAP) DE MOI BANG DANH MUC >= 20 DONG =====
INSERT INTO khoa SELECT 'DV'||lpad(n::text,2,'0'), 'Đơn vị giả lập '||lpad(n::text,2,'0'), NULL
FROM generate_series(1,12) n;
INSERT INTO lop VALUES ('24CNTT2','24CNTT2',2024,'7480201'),('24CNTT3','24CNTT3',2024,'7480201'),
 ('23CNTT1','23CNTT1',2023,'7480201'),('22CNTT1','22CNTT1',2022,'7480201'),('25CNTT1','25CNTT1',2025,'7480201'),
 ('25SPT','25SPT',2025,'7140209'),('25SPLY','25SPLY',2025,'7140211'),('25BC','25BC',2025,'7320101');
INSERT INTO giang_vien SELECT 'GV'||n, 'Giảng viên giả lập '||n, 'ThS.', 'TOANTIN' FROM generate_series(13,20) n;
INSERT INTO sinh_vien (mssv,ho_ten,ngay_sinh,gioi_tinh,email,ma_lop,ngay_nhap_hoc)
SELECT '24CT'||lpad(n::text,3,'0'), 'Sinh viên giả lập '||n, DATE '2006-01-01'+n*7,
       CASE WHEN n%2=0 THEN 'Nữ' ELSE 'Nam' END, 'gia.lap'||n||'@student.ued.udn.vn', '24CNTT1', DATE '2024-09-05'
FROM generate_series(3,32) n;
INSERT INTO mon_hoc VALUES
 ('IT1002','Kỹ thuật Lập trình',3,'GV02'),('IT2001','Cấu trúc Dữ liệu và Giải thuật',4,'GV13'),
 ('IT2002','Phân tích và Thiết kế Giải thuật',3,'GV13'),('IT3001','Trí tuệ Nhân tạo',3,'GV14'),
 ('TN1003','Toán rời rạc',3,'GV01'),('IT2003','Cơ sở Dữ liệu',3,'GV02'),
 ('IT2004','Phát triển Ứng dụng Web',3,'GV15'),('IT2005','Lập trình Hướng đối tượng',3,'GV15'),
 ('IT3002','Hệ điều hành',3,'GV16'),('IT3003','Mạng máy tính',3,'GV16'),
 ('IT3004','Công nghệ Phần mềm',3,'GV17'),('IT3005','Khai phá Dữ liệu',3,'GV18'),
 ('TN1004','Xác suất Thống kê',3,'GV01'),('IT4001','Kiến trúc Phần mềm',3,'GV19'),('IT4002','Học máy',3,'GV20');

-- ===== 3. HOC KY: CSV co 2021-1..2025-2, bo sung 2016-1..2020-2 va 2026-1, 2026-2 =====
INSERT INTO hoc_ky
SELECT y||'-'||k, 'Học kỳ '||k, y||'-'||(y+1), bd, kt,
       kt - 10,
       CASE WHEN y||'-'||k < '2026-1' THEN 'DA_KET_THUC' WHEN y||'-'||k = '2026-1' THEN 'DANG_MO' ELSE 'CHUA_MO' END
FROM generate_series(2016,2026) y CROSS JOIN generate_series(1,2) k
CROSS JOIN LATERAL (SELECT CASE k WHEN 1 THEN make_date(y,9,7) ELSE make_date(y+1,1,25) END AS bd) a
CROSS JOIN LATERAL (SELECT CASE k WHEN 1 THEN make_date(y+1,1,15) ELSE make_date(y+1,6,30) END AS kt) b;
-- Hoc ky dang mo: han huy luon o tuong lai tai thoi diem nap du lieu
UPDATE hoc_ky SET ngay_ket_thuc = GREATEST(ngay_ket_thuc, CURRENT_DATE+40),
                  han_huy_dang_ky = GREATEST(han_huy_dang_ky, CURRENT_DATE+30) WHERE ma_hk='2026-1';

INSERT INTO hoc_phan_truoc VALUES
 ('IT1002','IT1001',true),('IT2001','IT1002',true),('IT2002','IT2001',true),('IT3001','IT2002',true),
 ('IT2003','TN1003',true),('IT4283','IT2003',true),('IT4001','IT4283',true),('IT4001','IT2004',true),
 ('IT2005','IT1002',true),('IT3002','IT2001',true),('IT3003','IT3002',true),('IT3004','IT2005',true),
 ('IT3004','IT2003',true),('IT3005','IT2003',true),('IT3005','TN1004',true),('IT4002','IT3005',true),
 ('IT4002','TN1002',false),('TN1004','TN1001',true),('IT2004','IT2005',false),('IT3001','TN1003',false),
 ('IT2002','TN1003',false),('IT3003','IT1001',false);

-- ===== 4. LICH SU HOC: (mssv, mon, hk, gk, ck). Mon hoc truoc luon o hoc ky som hon =====
CREATE TEMP TABLE ls(mssv text, ma_mh text, ma_hk text, gk numeric, ck numeric) ON COMMIT DROP;
INSERT INTO ls VALUES
 ('22SPT01','TN1001','2022-2',8.0,7.5),
 ('22SPT02','TN1002','2023-1',6.5,7.0),
 ('24CT001','IT1001','2024-2',9.0,8.5),
 ('24CT002','IT4283','2025-1',7.0,6.0),
 ('23LY001','LY1001','2023-2',8.0,9.0),
 ('23LY002','LY1001','2024-1',9.0,8.0),
 ('24HOA001','HH1001','2024-2',5.5,6.5),
 ('23SINH001','SH1001','2023-2',7.5,7.0),
 ('23SINH002','MT1001','2024-1',9.0,9.5),
 ('22VAN001','VH1001','2022-2',6.0,6.5),
 ('22VAN002','VH1001','2023-1',7.0,7.5),
 ('24BC001','BC1001','2024-2',8.5,8.0),
 ('23SU001','SU1001','2023-2',6.0,5.5),
 ('23SU002','SU1001','2024-1',8.0,8.5),
 ('24CTXH001','TL1001','2024-2',7.5,8.0),
 ('22TH001','GD1001','2022-2',9.0,9.5),
 ('22TH002','GD1001','2023-1',8.0,7.0),
 ('23MN001','GD2001','2023-2',7.0,6.5),
 ('23MN002','GD2001','2024-1',8.5,9.0),
 ('24TC001','TC1001','2024-2',9.5,9.0),
 ('24CT002','TN1003','2024-1',7.0,7.0), ('24CT002','IT2003','2024-2',6.5,7.5);
INSERT INTO ls
SELECT '24CT'||lpad(n::text,3,'0'), v.mh, v.hk, 6+(n%7)*0.5, 5.5+((n*3+length(v.mh))%8)*0.5
FROM generate_series(3,32) n
CROSS JOIN (VALUES ('IT1001','2024-1'),('TN1001','2024-1'),('TN1003','2024-1'),
                   ('IT1002','2024-2'),('TN1002','2024-2'),('TN1004','2024-2'),
                   ('IT2001','2025-1'),('IT2003','2025-1'),
                   ('IT2005','2025-2'),('IT3002','2025-2')) v(mh,hk);

-- Moi cap (mon, hoc ky) lich su la mot lop da dong
INSERT INTO lop_hoc_phan (ma_lhp,ma_mh,ma_hk,ten_nhom,ma_gv,trang_thai)
SELECT 'LHP'||lpad((row_number() OVER (ORDER BY x.ma_hk,x.ma_mh))::text,3,'0'), x.ma_mh, x.ma_hk, 'N01', m.ma_gv, 'DA_DONG'
FROM (SELECT DISTINCT ma_mh, ma_hk FROM ls) x JOIN mon_hoc m USING (ma_mh);
-- Moi mon mot khung gio rieng (30 mon = 6 ngay x 5 ca) nen lich su khong trung lich
INSERT INTO lich_hoc (ma_lhp,thu_trong_tuan,tiet_bat_dau,tiet_ket_thuc,phong_hoc)
SELECT l.ma_lhp, 2+s.i%6, 1+(s.i/6)*2, 2+(s.i/6)*2, 'B-'||(101+s.i)
FROM lop_hoc_phan l JOIN (SELECT ma_mh, (row_number() OVER (ORDER BY ma_mh)-1)::int i FROM mon_hoc) s USING (ma_mh);

INSERT INTO dang_ky_hoc (mssv,ma_mh,ma_hk,ma_lhp,thoi_gian_dk,ghi_chu)
SELECT ls.mssv, ls.ma_mh, ls.ma_hk, l.ma_lhp, h.ngay_bat_dau-14, 'Dữ liệu lịch sử'
FROM ls JOIN lop_hoc_phan l USING (ma_mh,ma_hk) JOIN hoc_ky h USING (ma_hk)
ORDER BY ls.ma_hk, ls.mssv, ls.ma_mh;
-- CSV khong co diem chuyen can: GIA DINH diem_cc = diem_gk, khi do diem_tk = 0.4*gk + 0.6*ck
INSERT INTO diem (ma_dk,diem_cc,diem_gk,diem_ck)
SELECT d.ma_dk, ls.gk, ls.gk, ls.ck FROM dang_ky_hoc d JOIN ls USING (mssv,ma_mh,ma_hk);

-- ===== 5. HOC KY DANG MO 2026-1: LHP101..LHP120 =====
INSERT INTO lop_hoc_phan (ma_lhp,ma_mh,ma_hk,ten_nhom,ma_gv,si_so_toi_da)
SELECT v.lhp, v.mh, '2026-1', 'N01', m.ma_gv, v.td
FROM (VALUES ('LHP101','TN1003',50),('LHP102','IT1001',50),('LHP103','IT1002',50),('LHP104','IT2001',50),
 ('LHP105','IT3001',50),('LHP106','IT4001',50),('LHP107','IT4002',50),('LHP108','IT3003',50),
 ('LHP109','IT3004',50),('LHP110','IT2004',50),('LHP111','LY1001',50),('LHP112','HH1001',50),
 ('LHP113','SH1001',50),('LHP114','VH1001',50),('LHP115','BC1001',50),('LHP116','SU1001',50),
 ('LHP117','TL1001',50),('LHP118','IT2002',50),('LHP119','GD1001',2),('LHP120','TC1001',2)) v(lhp,mh,td)
JOIN mon_hoc m ON m.ma_mh=v.mh;
INSERT INTO lich_hoc (ma_lhp,thu_trong_tuan,tiet_bat_dau,tiet_ket_thuc,phong_hoc) VALUES
 ('LHP101',3,1,2,'A1-101'),('LHP102',3,3,5,'A1-102'),('LHP103',4,1,3,'A1-103'),('LHP104',4,7,9,'A1-104'),
 ('LHP105',5,1,3,'A2-201'),('LHP106',5,4,6,'A2-202'),('LHP107',5,7,9,'A2-203'),('LHP108',6,1,3,'A2-204'),
 ('LHP109',6,4,6,'A3-301'),('LHP110',6,7,9,'A3-302'),('LHP111',2,1,2,'A3-303'),('LHP112',2,3,5,'A3-304'),
 ('LHP113',2,7,9,'A4-401'),('LHP114',2,1,2,'A4-402'),('LHP115',3,7,9,'A4-403'),('LHP116',3,10,12,'A4-404'),
 ('LHP117',4,4,6,'A5-501'),('LHP118',7,1,3,'A5-502'),('LHP119',7,4,5,'A5-503'),('LHP120',7,7,8,'A5-504'),
 ('LHP101',7,9,10,'LAB-01'),('LHP102',7,11,12,'LAB-02'),('LHP103',6,10,11,'LAB-03'),
 ('LHP104',5,10,11,'LAB-04'),('LHP105',4,10,11,'LAB-05');
INSERT INTO dang_ky_hoc (mssv,ma_mh,ma_hk,ma_lhp,ghi_chu)
SELECT v.sv, l.ma_mh, l.ma_hk, l.ma_lhp, 'Đăng ký trực tuyến'
FROM (
  SELECT '24CT'||lpad(n::text,3,'0') sv, x.lhp
  FROM generate_series(4,23) n CROSS JOIN (VALUES ('LHP118'),('LHP109')) x(lhp)
  UNION ALL VALUES ('24CT024','LHP111'),('24CT025','LHP111'),('24CT001','LHP112'),('22SPT01','LHP113'),
   ('23LY001','LHP114'),('23SU001','LHP115'),
   ('24CT026','LHP119'),('24CT027','LHP119'),('24CT028','LHP120'),('24CT029','LHP120')
) v(sv,lhp) JOIN lop_hoc_phan l ON l.ma_lhp=v.lhp;
UPDATE lop_hoc_phan l SET si_so_hien_tai =
  (SELECT count(*) FROM dang_ky_hoc d WHERE d.ma_lhp=l.ma_lhp AND d.trang_thai='DA_DANG_KY');
COMMIT;
