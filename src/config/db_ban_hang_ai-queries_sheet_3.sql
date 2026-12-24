-- =====================================================================
-- SHEET 3 ("3-de xuat AI"): the 10 recommendation types + data check
-- Server: MySQL 8.4. Schema: db_ban_hang_ai. Needs db_ban_hang_ai-data.sql already loaded.
-- How to run: ONE statement at a time with Ctrl+Enter (the SET line and its query together
-- with Ctrl+Shift+Enter). Each block sets its own variables, so no block depends on another.
-- Titles below are the sheet's own titles. "Sheet B54-B64" = the cell range in the xlsx.
-- Column names differ from the sheet: GiaBan -> gia, DanhGia.SoSao -> rating.so_sao,
--   DanhMuc (name) -> danh_muc.ten_dm via san_pham.ma_dm, NgayBan -> hoa_don.ngay_mua.
-- NOT RUN YET: test each block in Workbench.
-- =====================================================================
USE db_ban_hang_ai;

-- ---------------------------------------------------------------------
-- SETUP (run once): the sheet's type 6 compares RAM, so san_pham gets a ram_gb column.
-- If you run it twice, ADD COLUMN fails with error 1060 (column exists). That is harmless.
-- ---------------------------------------------------------------------
ALTER TABLE san_pham ADD COLUMN ram_gb INT NULL;

-- RAM only makes sense for phones (1), laptops (2) and tablets (3). Other categories stay NULL.
-- CRC32 gives the same value on every run (RAND() would change each time).
UPDATE san_pham
SET ram_gb = ELT(1 + (CRC32(CONCAT('ram', ma_sp)) MOD 5), 4, 6, 8, 12, 16)
WHERE ma_dm IN (1, 2, 3);

-- Values from the sheet's table (Sheet B230-B233): iPhone 15 8GB, iPhone 16 8GB, Galaxy S24 12GB
UPDATE san_pham SET ram_gb = 8  WHERE ma_sp = 3;    -- iPhone 15
UPDATE san_pham SET ram_gb = 8  WHERE ma_sp = 1;    -- iPhone 16
UPDATE san_pham SET ram_gb = 12 WHERE ma_sp = 2;    -- Samsung Galaxy S24

SELECT ma_sp, ten_sp, thuong_hieu, ram_gb, gia FROM san_pham WHERE ma_sp IN (1, 2, 3);

-- =====================================================================
-- 1. Popular Recommendation (Sheet B27-B64)
--    Requirement: "Đề xuất các sản phẩm được mua nhiều nhất."
--    Returns: top 10 products by total quantity sold. Expected shape: Iphone 15 | 850 ...
-- =====================================================================
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
FROM chi_tiet_hoa_don ct
JOIN san_pham sp ON ct.MaSP = sp.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_ban DESC
LIMIT 10;

-- 1b. Same, last 7 days only (the sheet says "bán chạy nhất tuần này", Sheet B77)
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS tong_ban_tuan
FROM hoa_don hd
JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
JOIN san_pham sp ON sp.ma_sp = ct.MaSP
WHERE hd.ngay_mua >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_ban_tuan DESC
LIMIT 10;

-- =====================================================================
-- 2. Discount Recommendation (Sheet B81-B99)
--    Requirement: ROUND((GiaGoc - GiaBan) * 100 / GiaGoc, 2) AS PhanTramGiam, biggest first.
--    GiaBan is the column gia here. Expected shape: Iphone 15 | 0.2 (20 percent) ...
--    GiaGoc > 0 avoids dividing by zero.
-- =====================================================================
SELECT ma_sp, ten_sp, GiaGoc, gia,
       ROUND((GiaGoc - gia) * 100 / GiaGoc, 2) AS phan_tram_giam
FROM san_pham
WHERE GiaGoc > 0
ORDER BY phan_tram_giam DESC
LIMIT 10;

-- =====================================================================
-- 3. Related Product Recommendation (Sheet B114-B136)
--    Requirement: same category. Sheet query: WHERE DanhMuc = 'Điện thoại'.
--    Your table stores the category as ma_dm, so the name goes through danh_muc.
-- =====================================================================
-- 3a. By category name, as the sheet writes it
SELECT sp.ma_sp, sp.ten_sp, sp.gia
FROM san_pham sp
JOIN danh_muc dm ON dm.ma_dm = sp.ma_dm
WHERE dm.ten_dm = 'Điện thoại'
ORDER BY sp.ma_sp
LIMIT 10;

-- 3b. The customer views a product (sheet example: Iphone 15, Sheet B130); show the others in its category
SET @ma_sp = 3;     -- iPhone 15
SELECT sp.ma_sp, sp.ten_sp, sp.gia
FROM san_pham sp
WHERE sp.ma_dm = (SELECT ma_dm FROM san_pham WHERE ma_sp = @ma_sp)
  AND sp.ma_sp <> @ma_sp
ORDER BY sp.ma_sp
LIMIT 10;

-- =====================================================================
-- 4. Frequently Bought Together (Sheet B142-B181)
--    Requirement: pairs of products in the same invoice, counted (A.MaSP < B.MaSP so each pair appears once).
--    Expected shape: Iphone-Airpods | 512
-- =====================================================================
SELECT a.MaSP AS sp_a, pa.ten_sp AS ten_a,
       b.MaSP AS sp_b, pb.ten_sp AS ten_b,
       COUNT(*) AS so_lan_mua_cung
FROM chi_tiet_hoa_don a
JOIN chi_tiet_hoa_don b ON a.MaHD = b.MaHD AND a.MaSP < b.MaSP
JOIN san_pham pa ON pa.ma_sp = a.MaSP
JOIN san_pham pb ON pb.ma_sp = b.MaSP
GROUP BY a.MaSP, pa.ten_sp, b.MaSP, pb.ten_sp
ORDER BY so_lan_mua_cung DESC
LIMIT 20;

-- 4b. "Khách mua Iphone thường mua thêm ..." (Sheet B181): what is bought with one product
SET @ma_sp = 1;     -- iPhone 16
SELECT b.MaSP AS ma_sp, sp.ten_sp, COUNT(*) AS so_lan
FROM chi_tiet_hoa_don a
JOIN chi_tiet_hoa_don b ON a.MaHD = b.MaHD AND a.MaSP <> b.MaSP
JOIN san_pham sp ON sp.ma_sp = b.MaSP
WHERE a.MaSP = @ma_sp
GROUP BY b.MaSP, sp.ten_sp
ORDER BY so_lan DESC
LIMIT 10;

-- =====================================================================
-- 5. Collaborative Filtering (Sheet B185-B220)
--    Requirement: users with similar behaviour (A and B both bought Iphone + Airpods).
--    B also bought Apple Watch, so recommend Apple Watch to A.
--    Similarity = number of products two customers both bought.
-- =====================================================================
-- 5a. The 20 customers most similar to customer @ma_kh
SET @ma_kh = 100;
WITH user_product AS (
    SELECT DISTINCT hd.ma_kh, ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
)
SELECT b.ma_kh AS similar_user, COUNT(*) AS similarity
FROM user_product a
JOIN user_product b ON a.ma_sp = b.ma_sp AND a.ma_kh <> b.ma_kh
WHERE a.ma_kh = @ma_kh
GROUP BY b.ma_kh
ORDER BY similarity DESC, b.ma_kh
LIMIT 20;

-- 5b. Recommend: products those similar customers bought and @ma_kh has not
SET @ma_kh = 100;
WITH user_product AS (
    SELECT DISTINCT hd.ma_kh, ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
),
similar AS (
    SELECT b.ma_kh, COUNT(*) AS similarity
    FROM user_product a
    JOIN user_product b ON a.ma_sp = b.ma_sp AND a.ma_kh <> b.ma_kh
    WHERE a.ma_kh = @ma_kh
    GROUP BY b.ma_kh
    ORDER BY similarity DESC, b.ma_kh
    LIMIT 20
)
SELECT up.ma_sp, sp.ten_sp, COUNT(*) AS so_nguoi_tuong_tu_mua, SUM(s.similarity) AS score
FROM similar s
JOIN user_product up ON up.ma_kh = s.ma_kh
JOIN san_pham sp ON sp.ma_sp = up.ma_sp
WHERE up.ma_sp NOT IN (SELECT ma_sp FROM user_product WHERE ma_kh = @ma_kh)
GROUP BY up.ma_sp, sp.ten_sp
ORDER BY score DESC
LIMIT 10;

-- =====================================================================
-- 6. Content Based Recommendation (Sheet B224-B247)
--    Requirement: products similar in properties to the one the customer likes:
--    same brand (Hãng), same RAM, similar price (Giá), same segment.
--    Scoring: +1 same brand, +1 same RAM, +1 price within 30 percent. Same category is required.
--    Expected: for Iphone 15 the top result is Iphone 16 (Apple, 8GB, 24tr).
--    COALESCE(..., 0) because a NULL ram_gb would make the whole sum NULL.
-- =====================================================================
SET @ma_sp = 3;     -- iPhone 15
SELECT s.ma_sp, s.ten_sp, s.thuong_hieu, s.ram_gb, s.gia,
       COALESCE(s.thuong_hieu = b.thuong_hieu, 0)
     + COALESCE(s.ram_gb = b.ram_gb, 0)
     + COALESCE(s.gia BETWEEN b.gia * 0.7 AND b.gia * 1.3, 0) AS similarity
FROM san_pham s
JOIN san_pham b ON b.ma_sp = @ma_sp
WHERE s.ma_sp <> b.ma_sp
  AND s.ma_dm = b.ma_dm
ORDER BY similarity DESC, ABS(s.gia - b.gia)
LIMIT 10;

-- =====================================================================
-- 7. Rating Based Recommendation (Sheet B251-B283)
--    Requirement: AVG(SoSao) per product, highest first. Sheet table DanhGia = rating here.
--    HAVING COUNT(*) >= 20 so one 5-star rating cannot win. Expected shape: Airpods | 4.9
-- =====================================================================
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(AVG(r.so_sao), 2) AS rating,
       COUNT(*) AS so_danh_gia
FROM rating r
JOIN san_pham sp ON sp.ma_sp = r.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
HAVING COUNT(*) >= 20
ORDER BY rating DESC, so_danh_gia DESC
LIMIT 10;

-- =====================================================================
-- 8. Comment Sentiment Recommendation (Sheet B287-B309)
--    Requirement: analyse the comment text, not only the stars. Score per product (0.92 style),
--    then "the product is praised most for camera" (Sheet B309).
--    comment_sentiment.sentiment_score runs from -1 to +1.
-- =====================================================================
-- 8a. Sentiment score per product
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(AVG(cs.sentiment_score), 3) AS sentiment,
       COUNT(*) AS so_comment
FROM san_pham sp
JOIN comment c ON c.ma_sp = sp.ma_sp
JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY sentiment DESC, so_comment DESC
LIMIT 10;

-- 8b. What one product is praised for: its positive keywords, most frequent first
SET @ma_sp = 1;     -- iPhone 16
SELECT cs.extracted_keyword AS khen_ve, COUNT(*) AS so_lan
FROM comment c
JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
WHERE c.ma_sp = @ma_sp
  AND cs.sentiment_label = 'Positive'
GROUP BY cs.extracted_keyword
ORDER BY so_lan DESC
LIMIT 5;

-- =====================================================================
-- 9. Personalized Recommendation (Sheet B313-B342)
--    Requirement: History Purchase + Viewed Products + Rating + Comment + Demographic.
--    Customer example (Sheet B319-B322): bought iPhone and AirPods, viewed Apple Watch often.
-- =====================================================================
-- 9a. Purchase, views, rating and comment as points per product
--     (purchase 40, view 20, rating 10, comment 10; likes left out because the sheet does not list them)
SET @ma_kh = 100;
WITH user_interest AS (
    SELECT ct.MaSP AS ma_sp, 40 AS score
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
    WHERE hd.ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 20 FROM view_history WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM rating       WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM comment      WHERE ma_kh = @ma_kh
)
SELECT sp.ma_sp, sp.ten_sp, SUM(ui.score) AS tong_diem
FROM user_interest ui
JOIN san_pham sp ON sp.ma_sp = ui.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_diem DESC
LIMIT 10;

-- 9b. Demographic: what people like this customer buy (same gender, birth year within 5 years, same city),
--     leaving out what the customer already bought
SET @ma_kh = 100;
WITH me AS (
    SELECT gioi_tinh, nam_sinh, thanh_pho FROM khach_hang WHERE ma_kh = @ma_kh
),
peers AS (
    SELECT k.ma_kh
    FROM khach_hang k JOIN me
      ON k.gioi_tinh = me.gioi_tinh
     AND k.thanh_pho = me.thanh_pho
     AND k.nam_sinh BETWEEN me.nam_sinh - 5 AND me.nam_sinh + 5
    WHERE k.ma_kh <> @ma_kh
),
mine AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    WHERE hd.ma_kh = @ma_kh
)
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS peers_da_mua
FROM peers p
JOIN hoa_don hd ON hd.ma_kh = p.ma_kh
JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
JOIN san_pham sp ON sp.ma_sp = ct.MaSP
WHERE sp.ma_sp NOT IN (SELECT ma_sp FROM mine)
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY peers_da_mua DESC
LIMIT 10;

-- 9c. The sheet's full logic in one query: 9a points + demographic (2 points per peer purchase)
--     Products the customer already bought are left out (the sheet predicts NEW products, Sheet B326-B328)
SET @ma_kh = 100;
WITH me AS (
    SELECT gioi_tinh, nam_sinh, thanh_pho FROM khach_hang WHERE ma_kh = @ma_kh
),
peers AS (
    SELECT k.ma_kh
    FROM khach_hang k JOIN me
      ON k.gioi_tinh = me.gioi_tinh
     AND k.thanh_pho = me.thanh_pho
     AND k.nam_sinh BETWEEN me.nam_sinh - 5 AND me.nam_sinh + 5
    WHERE k.ma_kh <> @ma_kh
),
mine AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    WHERE hd.ma_kh = @ma_kh
),
points AS (
    SELECT ma_sp, 20 AS score FROM view_history WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM rating  WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM comment WHERE ma_kh = @ma_kh
    UNION ALL
    SELECT ct.MaSP, 2
    FROM peers p
    JOIN hoa_don hd ON hd.ma_kh = p.ma_kh
    JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
)
SELECT sp.ma_sp, sp.ten_sp, SUM(pt.score) AS tong_diem
FROM points pt
JOIN san_pham sp ON sp.ma_sp = pt.ma_sp
WHERE pt.ma_sp NOT IN (SELECT ma_sp FROM mine)
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_diem DESC
LIMIT 10;

-- =====================================================================
-- 10. Trending Recommendation (Hot) (Sheet B346-B374)
--     Requirement: Trend Score = sales + views + like + share + comment.
--     Expected shape: Iphone 16 | 9850
--     Every signal is totalled in its own CTE first, so joining them never multiplies rows.
-- =====================================================================
-- 10a. The sheet's formula literally: the plain sum of the five counts
WITH sales AS (SELECT MaSP AS ma_sp, SUM(SoLuong) AS v FROM chi_tiet_hoa_don GROUP BY MaSP),
     vw    AS (SELECT ma_sp, COUNT(*) AS v FROM view_history GROUP BY ma_sp),
     lk    AS (SELECT ma_sp, COUNT(*) AS v FROM product_like GROUP BY ma_sp),
     sh    AS (SELECT ma_sp, COUNT(*) AS v FROM product_share GROUP BY ma_sp),
     cm    AS (SELECT ma_sp, COUNT(*) AS v FROM comment GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       COALESCE(sales.v, 0) + COALESCE(vw.v, 0) + COALESCE(lk.v, 0)
     + COALESCE(sh.v, 0)    + COALESCE(cm.v, 0) AS trend_score
FROM san_pham sp
LEFT JOIN sales ON sales.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN sh ON sh.ma_sp = sp.ma_sp
LEFT JOIN cm ON cm.ma_sp = sp.ma_sp
ORDER BY trend_score DESC
LIMIT 10;

-- 10b. Weighted version (40/20/20/10/10), each signal scaled 0..1 by the best product,
--      so views (large numbers) do not swamp sales (small numbers)
WITH sales AS (SELECT MaSP AS ma_sp, SUM(SoLuong) AS v FROM chi_tiet_hoa_don GROUP BY MaSP),
     vw    AS (SELECT ma_sp, COUNT(*) AS v FROM view_history GROUP BY ma_sp),
     lk    AS (SELECT ma_sp, COUNT(*) AS v FROM product_like GROUP BY ma_sp),
     sh    AS (SELECT ma_sp, COUNT(*) AS v FROM product_share GROUP BY ma_sp),
     cm    AS (SELECT ma_sp, COUNT(*) AS v FROM comment GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(100 * ( 0.4 * COALESCE(sales.v,0) / (SELECT MAX(v) FROM sales)
                   + 0.2 * COALESCE(vw.v,0)    / (SELECT MAX(v) FROM vw)
                   + 0.2 * COALESCE(lk.v,0)    / (SELECT MAX(v) FROM lk)
                   + 0.1 * COALESCE(sh.v,0)    / (SELECT MAX(v) FROM sh)
                   + 0.1 * COALESCE(cm.v,0)    / (SELECT MAX(v) FROM cm) ), 1) AS trend_score
FROM san_pham sp
LEFT JOIN sales ON sales.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN sh ON sh.ma_sp = sp.ma_sp
LEFT JOIN cm ON cm.ma_sp = sp.ma_sp
ORDER BY trend_score DESC
LIMIT 10;

-- 10c. "Top sản phẩm HOT 24 giờ qua" (Sheet B374): views in the last 24 hours only
SELECT sp.ma_sp, sp.ten_sp, COUNT(*) AS luot_xem_24h
FROM view_history vh
JOIN san_pham sp ON sp.ma_sp = vh.ma_sp
WHERE vh.view_time >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY luot_xem_24h DESC
LIMIT 10;

-- =====================================================================
-- Data expansion and minimum data (Sheet B378-B411)
-- =====================================================================
-- Which of the sheet's suggested tables exist here? (sheet name -> your table)
--   KhachHang khach_hang | SanPham san_pham | DanhMuc danh_muc | HoaDon hoa_don | ChiTietHoaDon chi_tiet_hoa_don
--   DanhGia rating | BinhLuan comment | LikeSanPham product_like | ShareSanPham product_share
--   LichSuXem view_history | KhuyenMai khuyen_mai | Wishlist wishlist
SELECT t.sheet_name, t.my_table,
       IF(i.TABLE_NAME IS NULL, 'MISSING', 'ok') AS status
FROM (
    SELECT 'KhachHang' AS sheet_name, 'khach_hang' AS my_table UNION ALL
    SELECT 'SanPham', 'san_pham' UNION ALL
    SELECT 'DanhMuc', 'danh_muc' UNION ALL
    SELECT 'HoaDon', 'hoa_don' UNION ALL
    SELECT 'ChiTietHoaDon', 'chi_tiet_hoa_don' UNION ALL
    SELECT 'DanhGia', 'rating' UNION ALL
    SELECT 'BinhLuan', 'comment' UNION ALL
    SELECT 'LikeSanPham', 'product_like' UNION ALL
    SELECT 'ShareSanPham', 'product_share' UNION ALL
    SELECT 'LichSuXem', 'view_history' UNION ALL
    SELECT 'KhuyenMai', 'khuyen_mai' UNION ALL
    SELECT 'Wishlist', 'wishlist'
) t
LEFT JOIN information_schema.TABLES i
       ON i.TABLE_SCHEMA = 'db_ban_hang_ai' AND i.TABLE_NAME = t.my_table;

-- Row counts against the sheet's minimum (Sheet B403-B411).
-- The sheet says 1 customer, which looks like a typo: sheet 2 asks for 1,000.
SELECT 'khach_hang' AS bang, COUNT(*) AS co_san, 1000 AS toi_thieu FROM khach_hang UNION ALL
SELECT 'san_pham',            COUNT(*), 500  FROM san_pham UNION ALL
SELECT 'hoa_don',             COUNT(*), 20   FROM hoa_don UNION ALL
SELECT 'chi_tiet_hoa_don',    COUNT(*), 100  FROM chi_tiet_hoa_don UNION ALL
SELECT 'rating',              COUNT(*), 50   FROM rating UNION ALL
SELECT 'comment',             COUNT(*), 30   FROM comment UNION ALL
SELECT 'product_like',        COUNT(*), 100  FROM product_like UNION ALL
SELECT 'view_history',        COUNT(*), 500  FROM view_history;
