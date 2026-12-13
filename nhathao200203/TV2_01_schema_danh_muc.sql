-- =====================================================================
-- PHAN LUOC DO 4 BANG DANH MUC CUA THANH VIEN 2: TRAN XUAN NHAT HAO
-- Dong gop vao tep: src/01_schema.sql
-- =====================================================================

-- ===================== PHAN 1: 4 BANG DANH MUC (TV2) =================
CREATE TABLE khoa (
    ma_khoa    VARCHAR(10)  PRIMARY KEY,
    ten_khoa   VARCHAR(100) NOT NULL UNIQUE,
    van_phong  VARCHAR(100) NOT NULL
);

CREATE TABLE hoc_ky (
    ma_hk            VARCHAR(10) PRIMARY KEY,
    nam_hoc          VARCHAR(15) NOT NULL,
    hoc_ky_so        SMALLINT    NOT NULL CHECK (hoc_ky_so IN (1, 2, 3)),
    ngay_bat_dau     DATE        NOT NULL,
    ngay_ket_thuc    DATE        NOT NULL,
    han_huy_dang_ky  DATE        NOT NULL,
    trang_thai       VARCHAR(20) NOT NULL DEFAULT 'CHUA_MO'
                     CHECK (trang_thai IN ('CHUA_MO', 'DANG_MO', 'DA_KET_THUC')),
    -- Quy tac R1
    CONSTRAINT ck_hk_thoi_gian CHECK (
        ngay_bat_dau < ngay_ket_thuc
        AND han_huy_dang_ky BETWEEN ngay_bat_dau AND ngay_ket_thuc
    )
);

CREATE TABLE sinh_vien (
    ma_sv      VARCHAR(12)  PRIMARY KEY,
    ho_ten     VARCHAR(100) NOT NULL,
    ngay_sinh  DATE         NOT NULL
               CHECK (ngay_sinh <= DATE '2010-01-01'),   -- >= 16 tuoi
    gioi_tinh  VARCHAR(10)  NOT NULL CHECK (gioi_tinh IN ('Nam', 'Nữ', 'Khác')),
    email      VARCHAR(120) NOT NULL UNIQUE,
    khoa_hoc   SMALLINT     NOT NULL CHECK (khoa_hoc >= 2020),
    ma_khoa    VARCHAR(10)  NOT NULL REFERENCES khoa(ma_khoa) ON UPDATE CASCADE,
    trang_thai VARCHAR(20)  NOT NULL DEFAULT 'DANG_HOC'
               CHECK (trang_thai IN ('DANG_HOC', 'BAO_LUU', 'THOI_HOC', 'TOT_NGHIEP'))
);

CREATE TABLE hoc_phan (
    ma_hp       VARCHAR(12)  PRIMARY KEY,
    ten_hp      VARCHAR(150) NOT NULL,
    so_tin_chi  SMALLINT     NOT NULL CHECK (so_tin_chi BETWEEN 1 AND 10),   -- Quy tac R2
    loai_hp     VARCHAR(20)  NOT NULL CHECK (loai_hp IN ('BAT_BUOC', 'TU_CHON')),
    ma_khoa     VARCHAR(10)  NOT NULL REFERENCES khoa(ma_khoa) ON UPDATE CASCADE
);

