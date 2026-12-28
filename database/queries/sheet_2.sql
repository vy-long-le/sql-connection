-- =====================================================================
-- SHEET 2 ONLY (Recommendation): the 8 recommendation types, SELECT queries only
-- Needs 02_seed.sql already loaded. Run one block at a time (Ctrl+Enter).
-- =====================================================================
USE db_ban_hang_ai;

-- 1. BEST SELLER: top 10 products by quantity sold
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
FROM chi_tiet_hoa_don ct
JOIN san_pham sp ON ct.MaSP = sp.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_ban DESC
LIMIT 10;

-- Query used by the website (10 is the default limit):
SELECT sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
FROM hoa_don hd
JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
JOIN san_pham sp ON sp.ma_sp = ct.MaSP
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_ban DESC
LIMIT 10;

-- 2. TRENDING: 40% sales + 20% views + 20% likes + 10% shares + 10% comments
--    (each signal is first divided by the best product's value, so all are on a 0..1 scale)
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
                   + 0.1 * COALESCE(cm.v,0)    / (SELECT MAX(v) FROM cm) ), 1) AS trending_score
FROM san_pham sp
LEFT JOIN sales ON sales.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN sh ON sh.ma_sp = sp.ma_sp
LEFT JOIN cm ON cm.ma_sp = sp.ma_sp
ORDER BY trending_score DESC
LIMIT 10;

-- 3a. FREQUENTLY BOUGHT TOGETHER: top 20 pairs in the same invoice
SELECT a.MaSP AS sp_a, pa.ten_sp AS ten_a, b.MaSP AS sp_b, pb.ten_sp AS ten_b, COUNT(*) AS frequency
FROM chi_tiet_hoa_don a
JOIN chi_tiet_hoa_don b ON a.MaHD = b.MaHD AND a.MaSP < b.MaSP
JOIN san_pham pa ON pa.ma_sp = a.MaSP
JOIN san_pham pb ON pb.ma_sp = b.MaSP
GROUP BY a.MaSP, pa.ten_sp, b.MaSP, pb.ten_sp
ORDER BY frequency DESC
LIMIT 20;

-- 3b. ... for one product: "customers who bought iPhone 16 also bought"
SET @ma_sp = 1;
SELECT b.MaSP AS ma_sp, sp.ten_sp, COUNT(*) AS frequency
FROM chi_tiet_hoa_don a
JOIN chi_tiet_hoa_don b ON a.MaHD = b.MaHD AND a.MaSP <> b.MaSP
JOIN san_pham sp ON sp.ma_sp = b.MaSP
WHERE a.MaSP = @ma_sp
GROUP BY b.MaSP, sp.ten_sp
ORDER BY frequency DESC
LIMIT 10;

-- Query used by the website (confidence and lift are calculated by the server):
SELECT p.*,
    (SELECT COUNT(DISTINCT ct.MaHD)
        FROM chi_tiet_hoa_don ct JOIN hoa_don h ON h.ma_hd = ct.MaHD
    WHERE ct.MaSP = @ma_sp) AS chosen_orders,
    (SELECT COUNT(DISTINCT ct.MaHD)
        FROM chi_tiet_hoa_don ct JOIN hoa_don h ON h.ma_hd = ct.MaHD
    WHERE ct.MaSP = p.ma_sp) AS other_orders,
    (SELECT COUNT(*) FROM hoa_don) AS total_orders 
FROM (
    SELECT ct2.MaSP AS ma_sp, sp.ten_sp, COUNT(DISTINCT ct1.MaHD) AS pair_count
        FROM chi_tiet_hoa_don ct1
        JOIN chi_tiet_hoa_don ct2 ON ct1.MaHD = ct2.MaHD AND ct1.MaSP <> ct2.MaSP
        JOIN san_pham sp ON sp.ma_sp = ct2.MaSP
        JOIN hoa_don h ON h.ma_hd = ct2.MaHD
    WHERE ct1.MaSP = @ma_sp
    GROUP BY ct2.MaSP, sp.ten_sp
    ORDER BY pair_count DESC
    LIMIT 10
) AS p
ORDER BY p.pair_count DESC;

-- 4. CATEGORY RECOMMENDATION: the customer is looking at product @ma_sp, show the same category
SET @ma_sp = 1;
SELECT *
FROM san_pham
WHERE ma_dm = (SELECT ma_dm FROM san_pham WHERE ma_sp = @ma_sp)
  AND ma_sp <> @ma_sp
LIMIT 10;

-- 5. RATING RECOMMENDATION: best average stars (at least 20 ratings, so one 5-star cannot win)
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(r.so_sao), 2) AS avg_rating, COUNT(*) AS so_danh_gia
FROM rating r
JOIN san_pham sp ON sp.ma_sp = r.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
HAVING COUNT(*) >= 20
ORDER BY avg_rating DESC, so_danh_gia DESC
LIMIT 10;

-- 6. SENTIMENT RECOMMENDATION: products with the most positive comments (score -1 .. +1)
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 3) AS avg_sentiment, COUNT(*) AS so_comment
FROM san_pham sp
JOIN comment c ON c.ma_sp = sp.ma_sp
JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
HAVING COUNT(*) >= 20
ORDER BY avg_sentiment DESC
LIMIT 10;

-- 7a. COLLABORATIVE FILTERING: the 20 customers most like customer 100 (shared purchased products)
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

-- 7b. ... and recommend what those customers bought but customer 100 has not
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
SELECT up.ma_sp, sp.ten_sp, SUM(s.similarity) AS score
FROM similar s
JOIN user_product up ON up.ma_kh = s.ma_kh
JOIN san_pham sp ON sp.ma_sp = up.ma_sp
WHERE up.ma_sp NOT IN (SELECT ma_sp FROM user_product WHERE ma_kh = @ma_kh)
GROUP BY up.ma_sp, sp.ten_sp
ORDER BY score DESC
LIMIT 10;

-- 8. PERSONALIZED: 40% purchase + 20% view + 15% like + 10% comment + 15% rating
--    products customer @ma_kh showed interest in but has NOT bought yet
SET @ma_kh = 100;
WITH purchased AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    WHERE hd.ma_kh = @ma_kh
),
interest AS (
    SELECT ma_sp, 20 AS pts FROM (SELECT DISTINCT ma_sp FROM view_history  WHERE ma_kh = @ma_kh) v
    UNION ALL
    SELECT ma_sp, 15 FROM (SELECT DISTINCT ma_sp FROM product_like  WHERE ma_kh = @ma_kh) l
    UNION ALL
    SELECT ma_sp, 10 FROM (SELECT DISTINCT ma_sp FROM comment       WHERE ma_kh = @ma_kh) c
    UNION ALL
    SELECT ma_sp, 15 FROM (SELECT DISTINCT ma_sp FROM rating        WHERE ma_kh = @ma_kh) r
)
SELECT sp.ma_sp, sp.ten_sp, SUM(i.pts) AS score
FROM interest i
JOIN san_pham sp ON sp.ma_sp = i.ma_sp
WHERE i.ma_sp NOT IN (SELECT ma_sp FROM purchased)
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY score DESC, sp.ma_sp
LIMIT 10;
