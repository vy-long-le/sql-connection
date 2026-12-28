DROP SCHEMA IF EXISTS db_ban_hang_ai;
CREATE SCHEMA db_ban_hang_ai;
USE db_ban_hang_ai;

DROP TABLE IF EXISTS comment;
DROP TABLE IF EXISTS rating;
DROP TABLE IF EXISTS product_like;
DROP TABLE IF EXISTS view_history;
DROP TABLE IF EXISTS chi_tiet_hoa_don;
DROP TABLE IF EXISTS hoa_don;
DROP TABLE IF EXISTS san_pham;
DROP TABLE IF EXISTS danh_muc;
DROP TABLE IF EXISTS khach_hang;

CREATE TABLE khach_hang (
    ma_kh INT PRIMARY KEY,
    ho_ten NVARCHAR(100),
    gioi_tinh CHAR(1),
    nam_sinh INT,
    thanh_pho NVARCHAR(100),
    ngay_dang_ky DATETIME
);

CREATE TABLE danh_muc (
    ma_dm INT PRIMARY KEY,
    ten_dm NVARCHAR(100)
);

CREATE TABLE san_pham (
    ma_sp INT PRIMARY KEY,
    ten_sp NVARCHAR(200),
    ma_dm INT,
    thuong_hieu NVARCHAR(100),
    gia DECIMAL(15, 0),
    GiaGoc DECIMAL(15, 0),
    NgayTao DATETIME
);

CREATE TABLE hoa_don (
    ma_hd BIGINT PRIMARY KEY,
    ma_kh INT,
    ngay_mua DATETIME,
    tong_tien DECIMAL(15 , 0 ) DEFAULT 0
);

CREATE TABLE chi_tiet_hoa_don(
    ID BIGINT AUTO_INCREMENT PRIMARY KEY,
    MaHD BIGINT,
    MaSP INT,
    SoLuong INT,
    DonGia DECIMAL(15, 0)
);

CREATE TABLE view_history(
    view_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    ma_kh INT,
    ma_sp INT,
    view_time DATETIME
);

CREATE TABLE product_like (
    like_id BIGINT PRIMARY KEY,
    ma_kh INT,
    ma_sp INT,
    like_date DATETIME
);

CREATE TABLE rating(
    rating_id BIGINT PRIMARY KEY,
    ma_kh INT,
    ma_sp INT,
    so_sao INT,
    ngay_danh_gia DATETIME
);

CREATE TABLE comment(
    comment_id BIGINT PRIMARY KEY,
    ma_kh INT,
    ma_sp INT,
    noi_dung NVARCHAR(500),
    ngay_binh_luan DATETIME
);






