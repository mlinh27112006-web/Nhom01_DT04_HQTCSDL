-- =====================================================================
-- PHAN LUOC DO 4 BANG NGHIEP VU CUA THANH VIEN 3: THAI NGUYEN AN
-- Dong gop vao tep: src/01_schema.sql (kem tep src/02_data.sql day du)
-- =====================================================================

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
