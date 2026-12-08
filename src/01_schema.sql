-- =====================================================================
-- 01_schema.sql  |  DT04 - He thong CSDL Dang ky hoc phan (PostgreSQL 18)
-- Hoc phan: He quan tri co so du lieu (31241283) - DH Su pham Da Nang
-- Phan 1 (khoa, hoc_ky, sinh_vien, hoc_phan) : Thanh vien 2 (Bang 3.1)
-- Phan 2 (hoc_phan_truoc, lop_hoc_phan, lich_hoc, dang_ky_hoc_phan)
--                                           : Thanh vien 3 (Bang 3.2)
-- =====================================================================

DROP VIEW IF EXISTS vw_thoi_khoa_bieu_sv CASCADE;
DROP MATERIALIZED VIEW IF EXISTS mv_thong_ke_dang_ky_lhp CASCADE;

DROP TABLE IF EXISTS ket_qua_kiem_thu, dang_ky_hoc_phan, lich_hoc, lop_hoc_phan,
                     hoc_phan_truoc, hoc_phan, sinh_vien, hoc_ky, khoa CASCADE;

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

-- ================= PHAN 2: 4 BANG NGHIEP VU (THANH VIEN 3) ===========
CREATE TABLE hoc_phan_truoc (
    ma_hp         VARCHAR(12) NOT NULL REFERENCES hoc_phan(ma_hp) ON DELETE CASCADE,
    ma_hp_truoc   VARCHAR(12) NOT NULL REFERENCES hoc_phan(ma_hp) ON DELETE RESTRICT,
    bat_buoc_dat  BOOLEAN     NOT NULL DEFAULT TRUE,
    PRIMARY KEY (ma_hp, ma_hp_truoc),
    CONSTRAINT ck_hpt_khac_nhau CHECK (ma_hp <> ma_hp_truoc)                 -- Quy tac R3
);

CREATE TABLE lop_hoc_phan (
    ma_lhp          VARCHAR(15)  PRIMARY KEY,
    ma_hp           VARCHAR(12)  NOT NULL REFERENCES hoc_phan(ma_hp) ON UPDATE CASCADE,
    ma_hk           VARCHAR(10)  NOT NULL REFERENCES hoc_ky(ma_hk) ON UPDATE CASCADE,
    ten_nhom        VARCHAR(30)  NOT NULL,
    giang_vien      VARCHAR(100) NOT NULL,
    si_so_toi_da    INT          NOT NULL DEFAULT 60 CHECK (si_so_toi_da > 0),
    si_so_hien_tai  INT          NOT NULL DEFAULT 0,
    trang_thai      VARCHAR(20)  NOT NULL DEFAULT 'DANG_MO'
                    CHECK (trang_thai IN ('DANG_MO', 'DA_KHOA', 'DA_HUY', 'DA_DONG')),
    CONSTRAINT uq_lhp_hp_hk_nhom UNIQUE (ma_hp, ma_hk, ten_nhom),
    CONSTRAINT ck_lhp_si_so CHECK (si_so_hien_tai >= 0
                                   AND si_so_hien_tai <= si_so_toi_da)       -- Quy tac R9
);
CREATE INDEX idx_lhp_hk ON lop_hoc_phan(ma_hk, trang_thai);

CREATE TABLE lich_hoc (
    ma_lich        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma_lhp         VARCHAR(15) NOT NULL REFERENCES lop_hoc_phan(ma_lhp) ON DELETE CASCADE,
    thu_trong_tuan SMALLINT    NOT NULL CHECK (thu_trong_tuan BETWEEN 2 AND 8), -- Quy tac R2
    tiet_bat_dau   SMALLINT    NOT NULL CHECK (tiet_bat_dau BETWEEN 1 AND 12),
    tiet_ket_thuc  SMALLINT    NOT NULL CHECK (tiet_ket_thuc BETWEEN 1 AND 12),
    phong_hoc      VARCHAR(30) NOT NULL,
    CONSTRAINT ck_lich_tiet CHECK (tiet_bat_dau <= tiet_ket_thuc)
);
CREATE INDEX idx_lich_lhp ON lich_hoc(ma_lhp);

CREATE TABLE dang_ky_hoc_phan (
    ma_dk         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma_sv         VARCHAR(12)  NOT NULL REFERENCES sinh_vien(ma_sv) ON UPDATE CASCADE,
    ma_lhp        VARCHAR(15)  NOT NULL REFERENCES lop_hoc_phan(ma_lhp) ON UPDATE CASCADE,
    thoi_gian_dk  TIMESTAMP    NOT NULL DEFAULT NOW(),
    diem_tong_ket NUMERIC(4,2) CHECK (diem_tong_ket BETWEEN 0.00 AND 10.00),
    trang_thai    VARCHAR(20)  NOT NULL DEFAULT 'DA_DANG_KY'
                  CHECK (trang_thai IN ('DA_DANG_KY', 'DA_HUY', 'DA_DAT', 'KHONG_DAT')),
    ghi_chu       VARCHAR(200),
    CONSTRAINT uq_dk_sv_lhp UNIQUE (ma_sv, ma_lhp)                           -- Quy tac R6
);
CREATE INDEX idx_dk_lhp ON dang_ky_hoc_phan(ma_lhp, trang_thai);
CREATE INDEX idx_dk_sv_tt ON dang_ky_hoc_phan(ma_sv, trang_thai);
