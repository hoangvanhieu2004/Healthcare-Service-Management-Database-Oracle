-- 01_create_tables.sql
-- Tạo 11 bảng theo sơ đồ ERD (Oracle). Chạy file này đầu tiên.

CREATE TABLE BenhNhan (
    MaBN      VARCHAR2(10) PRIMARY KEY,
    HoTen     NVARCHAR2(100),
    NgaySinh  DATE,
    GioiTinh  VARCHAR2(10),
    SDT       VARCHAR2(15),
    DiaChi    NVARCHAR2(200)
);

CREATE TABLE NhanVien (
    MaNV    VARCHAR2(10) PRIMARY KEY,
    HoTen   NVARCHAR2(100),
    ChucVu  VARCHAR2(50),
    SDT     VARCHAR2(15)
);

CREATE TABLE DichVu (
    MaDV    VARCHAR2(10) PRIMARY KEY,
    TenDV   NVARCHAR2(100),
    DonGia  NUMBER(10,2)
);

CREATE TABLE PhongKham (
    MaPK    VARCHAR2(10) PRIMARY KEY,
    TenPK   NVARCHAR2(100),
    DiaChi  NVARCHAR2(200)
);

CREATE TABLE HoSoBenhAn (
    MaHSBA    VARCHAR2(10) PRIMARY KEY,
    MaBN      VARCHAR2(10) REFERENCES BenhNhan(MaBN),
    MaNV      VARCHAR2(10) REFERENCES NhanVien(MaNV),
    NgayKham  DATE,
    ChanDoan  NVARCHAR2(200)
);

CREATE TABLE ChiTietDichVu (
    MaHSBA   VARCHAR2(10) REFERENCES HoSoBenhAn(MaHSBA),
    MaDV     VARCHAR2(10) REFERENCES DichVu(MaDV),
    SoLuong  NUMBER,
    PRIMARY KEY (MaHSBA, MaDV)
);

CREATE TABLE Thuoc (
    MaThuoc    VARCHAR2(10) PRIMARY KEY,
    TenThuoc   NVARCHAR2(100),
    DonViTinh  VARCHAR2(20),
    DonGia     NUMBER(10,2)
);

CREATE TABLE DonThuoc (
    MaDT       VARCHAR2(10) PRIMARY KEY,
    MaHSBA     VARCHAR2(10) REFERENCES HoSoBenhAn(MaHSBA),
    NgayKeDon  DATE
);

CREATE TABLE ChiTietDonThuoc (
    MaDT     VARCHAR2(10) REFERENCES DonThuoc(MaDT),
    MaThuoc  VARCHAR2(10) REFERENCES Thuoc(MaThuoc),
    SoLuong  NUMBER,
    PRIMARY KEY (MaDT, MaThuoc)
);

CREATE TABLE LichHen (
    MaLH         VARCHAR2(10) PRIMARY KEY,
    MaBN         VARCHAR2(10) REFERENCES BenhNhan(MaBN),
    MaNV         VARCHAR2(10) REFERENCES NhanVien(MaNV),
    MaPK         VARCHAR2(10) REFERENCES PhongKham(MaPK),
    ThoiGianHen  DATE,
    GhiChu       NVARCHAR2(200)
);

CREATE TABLE TaiKhoan (
    TenDangNhap  VARCHAR2(50) PRIMARY KEY,
    MatKhau      VARCHAR2(100),
    MaNV         VARCHAR2(10) REFERENCES NhanVien(MaNV)
);
