-- 01_schema.sql | DT04: mo rong luoc do quan_ly_sinh_vien (Chuong 1)
-- Tac gia: xem phan cong trong THAY_DOI.md
DROP TABLE IF EXISTS ket_qua_kiem_thu, diem, dang_ky_hoc, lich_hoc, lop_hoc_phan, hoc_phan_truoc,
  mon_hoc, hoc_ky, sinh_vien, giang_vien, lop, nganh, khoa CASCADE;

-- ========== PHAN A: 9 BANG CUA LUOC DO GOC ==========
CREATE TABLE khoa (
  ma_khoa    VARCHAR(10) PRIMARY KEY,
  ten_khoa   VARCHAR(100) NOT NULL,
  dien_thoai VARCHAR(15));

CREATE TABLE nganh (
  ma_nganh  VARCHAR(10) PRIMARY KEY,
  ten_nganh VARCHAR(100) NOT NULL,
  ma_khoa   VARCHAR(10) NOT NULL REFERENCES khoa);

CREATE TABLE lop (
  ma_lop   VARCHAR(10) PRIMARY KEY,
  ten_lop  VARCHAR(50) NOT NULL,
  khoa_hoc INT NOT NULL CHECK (khoa_hoc >= 2000),
  ma_nganh VARCHAR(10) NOT NULL REFERENCES nganh);

CREATE TABLE giang_vien (
  ma_gv   VARCHAR(10) PRIMARY KEY,
  ho_ten  VARCHAR(100) NOT NULL,
  hoc_vi  VARCHAR(20),
  ma_khoa VARCHAR(10) NOT NULL REFERENCES khoa);

CREATE TABLE sinh_vien (
  mssv          VARCHAR(15) PRIMARY KEY,
  ho_ten        VARCHAR(100) NOT NULL,
  ngay_sinh     DATE,
  gioi_tinh     VARCHAR(5) CHECK (gioi_tinh IN ('Nam','Nữ')),
  noi_sinh      VARCHAR(100),
  dia_chi       VARCHAR(200),
  email         VARCHAR(100) UNIQUE,
  sdt           VARCHAR(15),
  ma_lop        VARCHAR(10) NOT NULL REFERENCES lop,
  ngay_nhap_hoc DATE,
  trang_thai    VARCHAR(20) NOT NULL DEFAULT 'Đang học'
                CHECK (trang_thai IN ('Đang học','Bảo lưu','Thôi học','Tốt nghiệp')));

-- hoc_ky: 3 cot goc + 4 cot mo rong cho nghiep vu dang ky (R1)
CREATE TABLE hoc_ky (
  ma_hk           VARCHAR(10) PRIMARY KEY,
  ten_hk          VARCHAR(50) NOT NULL,
  nam_hoc         VARCHAR(9)  NOT NULL,
  ngay_bat_dau    DATE NOT NULL,
  ngay_ket_thuc   DATE NOT NULL,
  han_huy_dang_ky DATE NOT NULL,
  trang_thai      VARCHAR(20) NOT NULL DEFAULT 'CHUA_MO'
                  CHECK (trang_thai IN ('CHUA_MO','DANG_MO','DA_KET_THUC')),
  CONSTRAINT ck_hk_thoi_gian CHECK (ngay_bat_dau < ngay_ket_thuc
    AND han_huy_dang_ky BETWEEN ngay_bat_dau AND ngay_ket_thuc));

CREATE TABLE mon_hoc (
  ma_mh      VARCHAR(10) PRIMARY KEY,
  ten_mh     VARCHAR(100) NOT NULL,
  so_tin_chi INT NOT NULL CHECK (so_tin_chi > 0),
  ma_gv      VARCHAR(10) REFERENCES giang_vien);

-- ========== PHAN B: 3 BANG MO RONG ==========
CREATE TABLE hoc_phan_truoc (
  ma_mh        VARCHAR(10) NOT NULL REFERENCES mon_hoc,
  ma_mh_truoc  VARCHAR(10) NOT NULL REFERENCES mon_hoc,
  bat_buoc_dat BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (ma_mh, ma_mh_truoc),
  CHECK (ma_mh <> ma_mh_truoc));                       -- R3

CREATE TABLE lop_hoc_phan (
  ma_lhp         VARCHAR(15) PRIMARY KEY,
  ma_mh          VARCHAR(10) NOT NULL REFERENCES mon_hoc,
  ma_hk          VARCHAR(10) NOT NULL REFERENCES hoc_ky,
  ten_nhom       VARCHAR(30) NOT NULL,
  ma_gv          VARCHAR(10) REFERENCES giang_vien,
  si_so_toi_da   INT NOT NULL DEFAULT 60 CHECK (si_so_toi_da > 0),
  si_so_hien_tai INT NOT NULL DEFAULT 0,
  trang_thai     VARCHAR(20) NOT NULL DEFAULT 'DANG_MO'
                 CHECK (trang_thai IN ('DANG_MO','DA_KHOA','DA_HUY','DA_DONG')),
  UNIQUE (ma_mh, ma_hk, ten_nhom),
  UNIQUE (ma_lhp, ma_mh, ma_hk),                       -- de dang_ky_hoc tham chieu
  CHECK (si_so_hien_tai BETWEEN 0 AND si_so_toi_da));  -- R9

CREATE TABLE lich_hoc (
  ma_lich        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ma_lhp         VARCHAR(15) NOT NULL REFERENCES lop_hoc_phan ON DELETE CASCADE,
  thu_trong_tuan SMALLINT NOT NULL CHECK (thu_trong_tuan BETWEEN 2 AND 8),
  tiet_bat_dau   SMALLINT NOT NULL CHECK (tiet_bat_dau BETWEEN 1 AND 12),
  tiet_ket_thuc  SMALLINT NOT NULL CHECK (tiet_ket_thuc BETWEEN 1 AND 12),
  phong_hoc      VARCHAR(30) NOT NULL,
  CHECK (tiet_bat_dau <= tiet_ket_thuc));              -- R2
CREATE INDEX idx_lich_lhp ON lich_hoc(ma_lhp);

-- ========== PHAN C: 2 BANG GOC CON LAI ==========
CREATE TABLE dang_ky_hoc (
  ma_dk        SERIAL PRIMARY KEY,
  mssv         VARCHAR(15) NOT NULL REFERENCES sinh_vien,
  ma_mh        VARCHAR(10) NOT NULL REFERENCES mon_hoc,
  ma_hk        VARCHAR(10) NOT NULL REFERENCES hoc_ky,
  ma_lhp       VARCHAR(15) NOT NULL,
  thoi_gian_dk TIMESTAMP NOT NULL DEFAULT now(),
  trang_thai   VARCHAR(20) NOT NULL DEFAULT 'DA_DANG_KY'
               CHECK (trang_thai IN ('DA_DANG_KY','DA_HUY')),
  ghi_chu      VARCHAR(200),
  UNIQUE (mssv, ma_lhp),
  FOREIGN KEY (ma_lhp, ma_mh, ma_hk) REFERENCES lop_hoc_phan (ma_lhp, ma_mh, ma_hk));
CREATE INDEX idx_dk_lhp ON dang_ky_hoc(ma_lhp, trang_thai);
CREATE INDEX idx_dk_sv  ON dang_ky_hoc(mssv, trang_thai);

CREATE TABLE diem (
  ma_dk   INT PRIMARY KEY REFERENCES dang_ky_hoc,
  diem_cc NUMERIC(4,2) CHECK (diem_cc BETWEEN 0 AND 10),
  diem_gk NUMERIC(4,2) CHECK (diem_gk BETWEEN 0 AND 10),
  diem_ck NUMERIC(4,2) CHECK (diem_ck BETWEEN 0 AND 10),
  diem_tk NUMERIC(4,2) GENERATED ALWAYS AS
          (ROUND(diem_cc*0.1 + diem_gk*0.3 + diem_ck*0.6, 2)) STORED);
