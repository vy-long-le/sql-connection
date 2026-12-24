-- =====================================================================
-- AI RECOMMENDATION DEMO - DATA FOR YOUR SCHEMA  (MariaDB 10.4 / MySQL 8)
-- Run order:  1) db_ban_hang_ai-schema.sql   2) THIS FILE   3) ai-02-queries.sql
-- Select all, Ctrl+Shift+Enter. Takes about 30-90 seconds (500,000 view rows).
-- Uses ONLY the tables/columns of db_ban_hang_ai-schema.sql, plus 5 new tables
-- (wishlist, product_share, sentiment_keyword, comment_sentiment, product_insight).
-- Random-looking values come from CRC32(), so every run gives the SAME data.
-- =====================================================================
USE db_ban_hang_ai;
SET autocommit = 1;
SET SQL_SAFE_UPDATES = 0;      -- Workbench 'safe update mode' (error 1175) blocks UPDATE without a key in WHERE; off for this session only
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE comment;
TRUNCATE TABLE rating;
TRUNCATE TABLE product_like;
TRUNCATE TABLE view_history;
TRUNCATE TABLE chi_tiet_hoa_don;
TRUNCATE TABLE hoa_don;
TRUNCATE TABLE san_pham;
TRUNCATE TABLE danh_muc;
TRUNCATE TABLE khach_hang;

-- ---------- indexes (each one is created only if it does not exist yet, so you can re-run this file) ----------
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'chi_tiet_hoa_don' AND index_name = 'idx_ct_hd_sp') = 0, 'ALTER TABLE chi_tiet_hoa_don ADD INDEX idx_ct_hd_sp (MaHD, MaSP)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'chi_tiet_hoa_don' AND index_name = 'idx_ct_sp') = 0, 'ALTER TABLE chi_tiet_hoa_don ADD INDEX idx_ct_sp (MaSP)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'product_like' AND index_name = 'idx_like_kh_sp') = 0, 'ALTER TABLE product_like ADD INDEX idx_like_kh_sp (ma_kh, ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'product_like' AND index_name = 'idx_like_sp') = 0, 'ALTER TABLE product_like ADD INDEX idx_like_sp (ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'rating' AND index_name = 'idx_rating_kh_sp') = 0, 'ALTER TABLE rating ADD INDEX idx_rating_kh_sp (ma_kh, ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'rating' AND index_name = 'idx_rating_sp') = 0, 'ALTER TABLE rating ADD INDEX idx_rating_sp (ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- ---------- 4 extra tables used by the sentiment / share parts ----------
DROP TABLE IF EXISTS product_insight;
DROP TABLE IF EXISTS comment_sentiment;
DROP TABLE IF EXISTS sentiment_keyword;
DROP TABLE IF EXISTS product_share;
DROP TABLE IF EXISTS wishlist;

CREATE TABLE product_share (
    share_id   BIGINT PRIMARY KEY,
    ma_kh      INT,
    ma_sp      INT,
    share_date DATETIME,
    INDEX idx_share_sp (ma_sp)
);
CREATE TABLE wishlist (
    ma_kh     INT,
    ma_sp     INT,
    ngay_them DATETIME,
    PRIMARY KEY (ma_kh, ma_sp),
    INDEX idx_wish_sp (ma_sp)
);
CREATE TABLE sentiment_keyword (
    keyword_id   INT AUTO_INCREMENT PRIMARY KEY,
    keyword_text NVARCHAR(100),
    category     NVARCHAR(50),
    weight       FLOAT
);
CREATE TABLE comment_sentiment (
    comment_id         BIGINT PRIMARY KEY,
    sentiment_score    FLOAT,
    sentiment_label    NVARCHAR(20),
    extracted_keyword  NVARCHAR(100)
);
CREATE TABLE product_insight (
    ma_sp                 INT PRIMARY KEY,
    positive_comment      INT,
    negative_comment      INT,
    avg_sentiment         FLOAT,
    main_positive_reason  NVARCHAR(100),
    main_negative_reason  NVARCHAR(100)
);
TRUNCATE TABLE product_share;

-- ---------- helper number table 1..500000 (dropped at the end) ----------
DROP TABLE IF EXISTS tmp_digits;
DROP TABLE IF EXISTS tmp_seq;
CREATE TABLE tmp_digits (d TINYINT PRIMARY KEY);
INSERT INTO tmp_digits VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);
CREATE TABLE tmp_seq (n INT PRIMARY KEY);
INSERT INTO tmp_seq
SELECT a.d + 10*b.d + 100*c.d + 1000*e.d + 10000*f.d + 100000*g.d + 1
FROM tmp_digits a, tmp_digits b, tmp_digits c, tmp_digits e, tmp_digits f, tmp_digits g
WHERE g.d < 5;

-- ---------- 1. danh_muc (20) ----------
INSERT INTO danh_muc VALUES
(1,'Điện thoại'),(2,'Laptop'),(3,'Tablet'),(4,'Tai nghe'),(5,'Smartwatch'),
(6,'Màn hình'),(7,'Gaming'),(8,'Loa'),(9,'Camera'),(10,'Phụ kiện'),
(11,'Chuột'),(12,'Bàn phím'),(13,'CPU'),(14,'RAM'),(15,'SSD'),
(16,'Mainboard'),(17,'VGA'),(18,'Máy in'),(19,'Router'),(20,'Khác');

-- ---------- 2. khach_hang (1,000) ----------
INSERT INTO khach_hang
SELECT n,
       CONCAT('Khách Hàng ', n),
       IF(n % 2 = 0, 'M', 'F'),
       1980 + (CRC32(CONCAT('ns', n)) MOD 25),
       ELT(1 + (CRC32(CONCAT('tp', n)) MOD 5), 'Hà Nội','TP.HCM','Đà Nẵng','Hải Phòng','Cần Thơ'),
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('dk', n)) MOD 2000) DAY)
FROM tmp_seq WHERE n <= 1000;

-- ---------- 3. san_pham (500) ----------
INSERT INTO san_pham
SELECT n,
       CONCAT('Sản phẩm ', n),
       1 + (CRC32(CONCAT('dm', n)) MOD 20),
       CONCAT('Brand ', 1 + (CRC32(CONCAT('br', n)) MOD 20)),
       ROUND(1000000 + (CRC32(CONCAT('gia', n)) MOD 50000000), -3),
       0,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('nt', n)) MOD 700) DAY)
FROM tmp_seq WHERE n <= 500;
-- list price is 0-30% above the selling price, so discounts are never negative
UPDATE san_pham SET GiaGoc = ROUND(gia * (1 + (CRC32(CONCAT('gg', ma_sp)) MOD 31) / 100), -3);

-- named products used in the sheet examples (ids 1-5 and 10 sit in the "top 20" group)
UPDATE san_pham SET ten_sp='iPhone 16',           ma_dm=1, thuong_hieu='Apple',   gia=24000000, GiaGoc=28000000 WHERE ma_sp=1;
UPDATE san_pham SET ten_sp='Samsung Galaxy S24',  ma_dm=1, thuong_hieu='Samsung', gia=21000000, GiaGoc=23000000 WHERE ma_sp=2;
UPDATE san_pham SET ten_sp='iPhone 15',           ma_dm=1, thuong_hieu='Apple',   gia=20000000, GiaGoc=25000000 WHERE ma_sp=3;
UPDATE san_pham SET ten_sp='AirPods Pro',         ma_dm=4, thuong_hieu='Apple',   gia=6000000,  GiaGoc=7000000  WHERE ma_sp=4;
UPDATE san_pham SET ten_sp='Apple Watch Ultra',   ma_dm=5, thuong_hieu='Apple',   gia=20000000, GiaGoc=22000000 WHERE ma_sp=5;
UPDATE san_pham SET ten_sp='Laptop XYZ',          ma_dm=2, thuong_hieu='XYZ',     gia=15000000, GiaGoc=16000000 WHERE ma_sp=10;

-- ---------- 4. hoa_don (20,000) ----------
INSERT INTO hoa_don
SELECT n,
       1 + (CRC32(CONCAT('hk', n)) MOD 1000),
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('hn', n)) MOD 730) DAY),
       0
FROM tmp_seq WHERE n <= 20000;

-- ---------- 5. chi_tiet_hoa_don (about 100,000 = 5 lines per order, no product twice in one order) ----------
DROP TABLE IF EXISTS tmp_ct;
CREATE TABLE tmp_ct (ma_hd BIGINT, ma_sp INT, sl INT, gia DECIMAL(15,0));

INSERT INTO tmp_ct
SELECT x.ma_hd, x.ma_sp, x.sl, sp.gia
FROM (
    SELECT (n - 1) DIV 5 + 1 AS ma_hd,
           CASE WHEN CRC32(CONCAT('a', n)) MOD 100 < 50
                THEN 1 + (CRC32(CONCAT('b', n)) MOD 20)
                ELSE 21 + (CRC32(CONCAT('c', n)) MOD 480) END AS ma_sp,
           1 + (CRC32(CONCAT('d', n)) MOD 5) AS sl
    FROM tmp_seq WHERE n <= 100000
) x
JOIN san_pham sp ON sp.ma_sp = x.ma_sp;

-- "frequently bought together": some orders also contain iPhone 16 + AirPods Pro / Apple Watch
INSERT INTO tmp_ct
SELECT hd.ma_hd, p.ma_sp, 1, sp.gia
FROM hoa_don hd
JOIN (SELECT 1 AS ma_sp UNION ALL SELECT 4) p
JOIN san_pham sp ON sp.ma_sp = p.ma_sp
WHERE CRC32(CONCAT('fbt1', hd.ma_hd)) MOD 7 = 0;
INSERT INTO tmp_ct
SELECT hd.ma_hd, p.ma_sp, 1, sp.gia
FROM hoa_don hd
JOIN (SELECT 1 AS ma_sp UNION ALL SELECT 5) p
JOIN san_pham sp ON sp.ma_sp = p.ma_sp
WHERE CRC32(CONCAT('fbt2', hd.ma_hd)) MOD 13 = 0;

-- one line per (order, product): GROUP BY removes the duplicates in one pass
INSERT INTO chi_tiet_hoa_don (MaHD, MaSP, SoLuong, DonGia)
SELECT ma_hd, ma_sp, MIN(sl), MIN(gia)
FROM tmp_ct
GROUP BY ma_hd, ma_sp
ORDER BY ma_hd, ma_sp;
DROP TABLE tmp_ct;

-- ---------- 6. tong_tien of each order ----------
UPDATE hoa_don hd
JOIN (SELECT MaHD, SUM(SoLuong * DonGia) AS total FROM chi_tiet_hoa_don GROUP BY MaHD) x
  ON x.MaHD = hd.ma_hd
SET hd.tong_tien = x.total;

-- ---------- 7. view_history (500,000 rows, loaded in 20 slices of 25,000 so no single statement runs long) ----------
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 1 AND 25000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 25001 AND 50000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 50001 AND 75000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 75001 AND 100000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 100001 AND 125000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 125001 AND 150000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 150001 AND 175000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 175001 AND 200000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 200001 AND 225000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 225001 AND 250000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 250001 AND 275000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 275001 AND 300000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 300001 AND 325000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 325001 AND 350000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 350001 AND 375000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 375001 AND 400000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 400001 AND 425000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 425001 AND 450000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 450001 AND 475000;
INSERT INTO view_history (ma_kh, ma_sp, view_time)
SELECT 1 + (CRC32(CONCAT('vk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('va', n)) MOD 100 < 45
            THEN 1 + (CRC32(CONCAT('vb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('vc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('vt', n)) MOD 600000) MINUTE)
FROM tmp_seq WHERE n BETWEEN 475001 AND 500000;

-- ---------- 8. product_like (about 100,000 tries; a customer can like a product only once) ----------
INSERT INTO product_like
SELECT MIN(n), ma_kh, ma_sp, MIN(d)
FROM (
    SELECT n,
           1 + (CRC32(CONCAT('lk', n)) MOD 1000) AS ma_kh,
           CASE WHEN CRC32(CONCAT('la', n)) MOD 100 < 50
                THEN 1 + (CRC32(CONCAT('lb', n)) MOD 20)
                ELSE 21 + (CRC32(CONCAT('lc', n)) MOD 480) END AS ma_sp,
           DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('lt', n)) MOD 365) DAY) AS d
    FROM tmp_seq WHERE n <= 100000
) g
GROUP BY ma_kh, ma_sp;

-- ---------- 9. rating (about 50,000 tries; one rating per customer and product): 70% 5-star, 15% 4-star, 15% 3-star ----------
INSERT INTO rating
SELECT MIN(n), ma_kh, ma_sp, MIN(n * 10 + so_sao) MOD 10, MIN(d)
FROM (
    SELECT n,
           1 + (CRC32(CONCAT('rk', n)) MOD 1000) AS ma_kh,
           IF(CASE WHEN CRC32(CONCAT('ra', n)) MOD 100 < 50
                   THEN 1 + (CRC32(CONCAT('rb', n)) MOD 20)
                   ELSE 21 + (CRC32(CONCAT('rc', n)) MOD 480) END = 10, 11,
              CASE WHEN CRC32(CONCAT('ra', n)) MOD 100 < 50
                   THEN 1 + (CRC32(CONCAT('rb', n)) MOD 20)
                   ELSE 21 + (CRC32(CONCAT('rc', n)) MOD 480) END) AS ma_sp,   -- product 10 only gets the hand-written ratings
           CASE WHEN CRC32(CONCAT('rs', n)) MOD 100 < 70 THEN 5
                WHEN CRC32(CONCAT('rs', n)) MOD 100 < 85 THEN 4
                ELSE 3 END AS so_sao,
           DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('rt', n)) MOD 365) DAY) AS d
    FROM tmp_seq WHERE n <= 50000
) g
GROUP BY ma_kh, ma_sp;

-- ---------- 10. comment (30,000) ----------
INSERT INTO comment
SELECT n,
       1 + (CRC32(CONCAT('ck', n)) MOD 1000),
       IF(1 + (CRC32(CONCAT('cp', n)) MOD 500) = 10, 11, 1 + (CRC32(CONCAT('cp', n)) MOD 500)),  -- product 10 only gets the hand-written comments
       ELT(1 + (CRC32(CONCAT('cn', n)) MOD 10),
           'Sản phẩm rất tốt','Pin rất trâu','Camera đẹp','Giá hợp lý','Máy chạy mượt',
           'Đóng gói cẩn thận','Giao hàng nhanh','Rất hài lòng','Hơi nóng khi chơi game','Đáng mua'),
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('ct', n)) MOD 365) DAY)
FROM tmp_seq WHERE n <= 30000;

-- ---------- 11. product_share (30,000) ----------
INSERT INTO product_share
SELECT n,
       1 + (CRC32(CONCAT('sk', n)) MOD 1000),
       CASE WHEN CRC32(CONCAT('sa', n)) MOD 100 < 50
            THEN 1 + (CRC32(CONCAT('sb', n)) MOD 20)
            ELSE 21 + (CRC32(CONCAT('sc', n)) MOD 480) END,
       DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('st', n)) MOD 365) DAY)
FROM tmp_seq WHERE n <= 30000;

-- ---------- 11b. wishlist (about 10,000; a customer can add a product only once) ----------
INSERT INTO wishlist
SELECT ma_kh, ma_sp, MIN(d)
FROM (
    SELECT 1 + (CRC32(CONCAT('wk', n)) MOD 1000) AS ma_kh,
           CASE WHEN CRC32(CONCAT('wa', n)) MOD 100 < 50
                THEN 1 + (CRC32(CONCAT('wb', n)) MOD 20)
                ELSE 21 + (CRC32(CONCAT('wc', n)) MOD 480) END AS ma_sp,
           DATE_SUB(NOW(), INTERVAL (CRC32(CONCAT('wt', n)) MOD 365) DAY) AS d
    FROM tmp_seq WHERE n <= 10000
) g
GROUP BY ma_kh, ma_sp;

-- ---------- 12. hand-written rows from the sheets (iPhone 16 = 1, Galaxy S24 = 2, Laptop XYZ = 10) ----------
INSERT INTO comment VALUES
(60001,1,1,'Pin rất trâu',NOW()),(60002,2,1,'Camera rất đẹp',NOW()),(60003,3,1,'Máy chạy cực mượt',NOW()),
(60004,4,1,'Rất hài lòng',NOW()),(60005,5,1,'Đáng mua',NOW()),
(60006,6,2,'Máy hơi nóng',NOW()),(60007,7,2,'Pin khá tốt',NOW()),(60008,8,2,'Camera đẹp',NOW()),
(60009,9,10,'Hay bị lỗi wifi',NOW()),(60010,10,10,'Khá thất vọng',NOW()),(60011,11,10,'Máy bị lag',NOW());

INSERT INTO product_like VALUES
(100001,1,1,NOW()),(100002,2,1,NOW()),(100003,3,1,NOW()),(100004,4,1,NOW()),
(100005,5,1,NOW()),(100006,6,1,NOW()),(100007,7,1,NOW()),(100008,8,1,NOW()),
(100009,9,2,NOW()),(100010,10,2,NOW()),(100011,11,2,NOW()),(100012,12,10,NOW());

INSERT INTO rating VALUES
(50001,1,1,5,NOW()),(50002,2,1,5,NOW()),(50003,3,1,4,NOW()),(50004,4,1,5,NOW()),(50005,5,1,5,NOW()),
(50006,6,2,4,NOW()),(50007,7,2,3,NOW()),(50008,8,2,4,NOW()),
(50009,9,10,2,NOW()),(50010,10,10,1,NOW());

INSERT INTO product_share VALUES
(30001,1,1,NOW()),(30002,2,1,NOW()),(30003,3,1,NOW()),(30004,4,1,NOW()),(30005,5,1,NOW()),
(30006,6,2,NOW()),(30007,7,2,NOW()),(30008,8,10,NOW());

-- index on comment BEFORE the sentiment steps, which read it many times
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'comment' AND index_name = 'idx_cmt_kh') = 0, 'ALTER TABLE comment ADD INDEX idx_cmt_kh (ma_kh)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'comment' AND index_name = 'idx_cmt_sp') = 0, 'ALTER TABLE comment ADD INDEX idx_cmt_sp (ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- ---------- 13. sentiment dictionary + result for every comment ----------
INSERT INTO sentiment_keyword (keyword_text, category, weight) VALUES
('tốt','Positive',0.8),('đẹp','Positive',0.8),('mượt','Positive',0.7),('nhanh','Positive',0.7),
('hài lòng','Positive',1),('trâu','Positive',0.8),('đáng mua','Positive',0.9),
('nóng','Negative',-0.5),('lỗi','Negative',-0.9),('tệ','Negative',-0.8),
('lag','Negative',-0.7),('đơ','Negative',-0.8),('thất vọng','Negative',-1);

-- one row per comment: the keyword with the strongest weight wins; no keyword = Neutral.
-- BINARY + LOWER = exact, accent-sensitive match ('đơ' must not match 'Đó' in "Đóng gói").
INSERT INTO comment_sentiment (comment_id, sentiment_score, sentiment_label, extracted_keyword)
SELECT c.comment_id,
       COALESCE(m.weight, 0),
       COALESCE(m.category, 'Neutral'),
       m.keyword_text
FROM comment c
LEFT JOIN (
    SELECT c2.comment_id, k.keyword_text, k.category, k.weight,
           ROW_NUMBER() OVER (PARTITION BY c2.comment_id
                              ORDER BY ABS(k.weight) DESC, k.keyword_id) AS rn
    FROM comment c2
    JOIN sentiment_keyword k
      ON BINARY LOWER(c2.noi_dung) LIKE BINARY CONCAT('%', k.keyword_text, '%')
) m ON m.comment_id = c.comment_id AND m.rn = 1;

-- ---------- 14. product_insight (computed from the real data, not typed by hand) ----------
INSERT INTO product_insight
WITH base AS (
    SELECT c.ma_sp, cs.sentiment_label AS lbl, cs.sentiment_score AS sc, cs.extracted_keyword AS kw
    FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
),
agg AS (
    SELECT ma_sp, SUM(lbl = 'Positive') AS pos, SUM(lbl = 'Negative') AS neg, AVG(sc) AS av
    FROM base GROUP BY ma_sp
),
kwc AS (
    SELECT ma_sp, lbl, kw, COUNT(*) AS f
    FROM base WHERE kw IS NOT NULL GROUP BY ma_sp, lbl, kw
),
rk AS (
    SELECT ma_sp, lbl, kw, ROW_NUMBER() OVER (PARTITION BY ma_sp, lbl ORDER BY f DESC, kw) AS rn
    FROM kwc
)
SELECT a.ma_sp, a.pos, a.neg, a.av, p.kw, n.kw
FROM agg a
LEFT JOIN rk p ON p.ma_sp = a.ma_sp AND p.lbl = 'Positive' AND p.rn = 1
LEFT JOIN rk n ON n.ma_sp = a.ma_sp AND n.lbl = 'Negative' AND n.rn = 1;

-- ---------- 15. more indexes (after the bulk load, so the load stays fast) ----------
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'hoa_don' AND index_name = 'idx_hd_kh') = 0, 'ALTER TABLE hoa_don ADD INDEX idx_hd_kh (ma_kh)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'san_pham' AND index_name = 'idx_sp_dm') = 0, 'ALTER TABLE san_pham ADD INDEX idx_sp_dm (ma_dm)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'san_pham' AND index_name = 'idx_sp_brand') = 0, 'ALTER TABLE san_pham ADD INDEX idx_sp_brand (thuong_hieu)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'view_history' AND index_name = 'idx_view_kh_sp') = 0, 'ALTER TABLE view_history ADD INDEX idx_view_kh_sp (ma_kh, ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s = IF((SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'view_history' AND index_name = 'idx_view_sp') = 0, 'ALTER TABLE view_history ADD INDEX idx_view_sp (ma_sp)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

DROP TABLE tmp_seq;
DROP TABLE tmp_digits;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------- row counts ----------
SELECT 'khach_hang' AS tbl, COUNT(*) AS n FROM khach_hang UNION ALL
SELECT 'danh_muc', COUNT(*) FROM danh_muc UNION ALL
SELECT 'san_pham', COUNT(*) FROM san_pham UNION ALL
SELECT 'hoa_don', COUNT(*) FROM hoa_don UNION ALL
SELECT 'chi_tiet_hoa_don', COUNT(*) FROM chi_tiet_hoa_don UNION ALL
SELECT 'view_history', COUNT(*) FROM view_history UNION ALL
SELECT 'product_like', COUNT(*) FROM product_like UNION ALL
SELECT 'rating', COUNT(*) FROM rating UNION ALL
SELECT 'comment', COUNT(*) FROM comment UNION ALL
SELECT 'product_share', COUNT(*) FROM product_share UNION ALL
SELECT 'wishlist', COUNT(*) FROM wishlist UNION ALL
SELECT 'comment_sentiment', COUNT(*) FROM comment_sentiment UNION ALL
SELECT 'sentiment_keyword', COUNT(*) FROM sentiment_keyword UNION ALL
SELECT 'product_insight', COUNT(*) FROM product_insight;

/* OPTIONAL - foreign keys, so Workbench draws relationship lines in the ERD.
   Remove the comment marks to enable. The data above already satisfies all of them.
ALTER TABLE san_pham         ADD FOREIGN KEY (ma_dm) REFERENCES danh_muc(ma_dm);
ALTER TABLE hoa_don           ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh);
ALTER TABLE chi_tiet_hoa_don ADD FOREIGN KEY (MaHD)  REFERENCES hoa_don(ma_hd),
                             ADD FOREIGN KEY (MaSP)  REFERENCES san_pham(ma_sp);
ALTER TABLE view_history     ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh),
                             ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
ALTER TABLE product_like     ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh),
                             ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
ALTER TABLE rating           ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh),
                             ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
ALTER TABLE comment          ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh),
                             ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
ALTER TABLE wishlist         ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh),
                             ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
ALTER TABLE product_share    ADD FOREIGN KEY (ma_kh) REFERENCES khach_hang(ma_kh),
                             ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
ALTER TABLE comment_sentiment ADD FOREIGN KEY (comment_id) REFERENCES comment(comment_id);
ALTER TABLE product_insight  ADD FOREIGN KEY (ma_sp) REFERENCES san_pham(ma_sp);
*/
