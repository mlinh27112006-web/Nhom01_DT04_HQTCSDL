-- Trich tu src/ ban moi. Tac gia: Trần Xuân Nhật Hào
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
