-- =====================================================================
-- AI RECOMMENDATION - QUERIES FOR YOUR SCHEMA (db_ban_hang_ai), MariaDB 10.4 / MySQL 8
-- Run ai-01-data.sql first. Then run ONE query at a time (Ctrl+Enter),
-- or select a block that starts with its SET line and run it with Ctrl+Shift+Enter.
-- Each block sets its own variables (@ma_kh, @ma_sp), so no block depends on another.
-- Changes from SQL Server: TOP n -> LIMIT n | DECLARE @x -> SET @x | ISNULL -> COALESCE
--   NEWID() -> RAND() | CREATE OR ALTER VIEW -> CREATE OR REPLACE VIEW | N'..' -> '..'
-- =====================================================================
USE db_ban_hang_ai;

-- ---------------------------------------------------------------------
-- 0. Check the data is loaded
-- ---------------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM khach_hang) AS khach_hang, (SELECT COUNT(*) FROM san_pham) AS san_pham,
       (SELECT COUNT(*) FROM hoa_don) AS hoa_don, (SELECT COUNT(*) FROM chi_tiet_hoa_don) AS chi_tiet,
       (SELECT COUNT(*) FROM view_history) AS views, (SELECT COUNT(*) FROM comment) AS comments;

-- =====================================================================
-- PART A. NON-PERSONALIZED
-- =====================================================================

-- A1. Best seller: top 10 products by quantity sold
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
FROM chi_tiet_hoa_don ct
JOIN san_pham sp ON sp.ma_sp = ct.MaSP
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_ban DESC
LIMIT 10;

-- A2. Best seller in the last 30 days only ("this week/month")
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
FROM hoa_don hd
JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
JOIN san_pham sp ON sp.ma_sp = ct.MaSP
WHERE hd.ngay_mua >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY tong_ban DESC
LIMIT 10;

-- A3. Discount: biggest % off (list price GiaGoc vs selling price gia)
SELECT ma_sp, ten_sp, GiaGoc, gia,
       ROUND((GiaGoc - gia) * 100 / GiaGoc, 2) AS phan_tram_giam
FROM san_pham
WHERE GiaGoc > 0
ORDER BY phan_tram_giam DESC
LIMIT 10;

-- A4. Related products: same category as the product being viewed
SET @ma_sp = 1;     -- iPhone 16
SELECT sp.ma_sp, sp.ten_sp, sp.gia
FROM san_pham sp
WHERE sp.ma_dm = (SELECT ma_dm FROM san_pham WHERE ma_sp = @ma_sp)
  AND sp.ma_sp <> @ma_sp
ORDER BY sp.ma_sp
LIMIT 10;

-- A5. Content-based: same brand AND same category AND price within +-30%
SET @ma_sp = 1;
SELECT s.ma_sp, s.ten_sp, s.thuong_hieu, s.gia
FROM san_pham s
JOIN san_pham base ON base.ma_sp = @ma_sp
WHERE s.ma_sp <> base.ma_sp
  AND s.ma_dm = base.ma_dm
  AND s.thuong_hieu = base.thuong_hieu
  AND s.gia BETWEEN base.gia * 0.7 AND base.gia * 1.3
ORDER BY ABS(s.gia - base.gia)
LIMIT 10;

-- A6. Top rated (needs at least 20 ratings so one 5-star does not win)
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(r.so_sao), 2) AS avg_rating, COUNT(*) AS so_danh_gia
FROM rating r
JOIN san_pham sp ON sp.ma_sp = r.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
HAVING COUNT(*) >= 20
ORDER BY avg_rating DESC, so_danh_gia DESC
LIMIT 10;

-- A7. Trending (Hot): 40% sales + 20% views + 20% likes + 10% shares + 10% comments
-- every signal is scaled 0..1 by the best product first, so big counts do not swamp small ones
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

-- =====================================================================
-- PART B. FREQUENTLY BOUGHT TOGETHER (market basket)
-- =====================================================================

-- B1. Top 20 product pairs bought in the same invoice
SELECT a.MaSP AS sp_a, pa.ten_sp AS ten_a, b.MaSP AS sp_b, pb.ten_sp AS ten_b, COUNT(*) AS so_lan_mua_cung
FROM chi_tiet_hoa_don a
JOIN chi_tiet_hoa_don b ON a.MaHD = b.MaHD AND a.MaSP < b.MaSP
JOIN san_pham pa ON pa.ma_sp = a.MaSP
JOIN san_pham pb ON pb.ma_sp = b.MaSP
GROUP BY a.MaSP, pa.ten_sp, b.MaSP, pb.ten_sp
ORDER BY so_lan_mua_cung DESC
LIMIT 20;

-- B2. "Customers who bought product @ma_sp also bought ..."
SET @ma_sp = 1;     -- iPhone 16
SELECT b.MaSP AS ma_sp, sp.ten_sp, COUNT(*) AS frequency
FROM chi_tiet_hoa_don a
JOIN chi_tiet_hoa_don b ON a.MaHD = b.MaHD AND a.MaSP <> b.MaSP
JOIN san_pham sp ON sp.ma_sp = b.MaSP
WHERE a.MaSP = @ma_sp
GROUP BY b.MaSP, sp.ten_sp
ORDER BY frequency DESC
LIMIT 10;

-- =====================================================================
-- PART C. COLLABORATIVE FILTERING (customers with similar purchases)
-- =====================================================================

-- C1. The 20 customers most similar to customer @ma_kh (number of shared products)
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

-- C2. Recommend: products the 20 most similar customers bought, which @ma_kh has not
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
-- PART D. PERSONALIZED (customer @ma_kh)
-- =====================================================================

-- D1. Simple scoring: purchase 40, view 20, like 20, rating 10, comment 10
SET @ma_kh = 100;
WITH user_interest AS (
    SELECT ct.MaSP AS ma_sp, 40 AS score FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD WHERE hd.ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 20 FROM view_history WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 20 FROM product_like WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM rating       WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM comment      WHERE ma_kh = @ma_kh
)
SELECT sp.ma_sp, sp.ten_sp, SUM(ui.score) AS total_score
FROM user_interest ui
JOIN san_pham sp ON sp.ma_sp = ui.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY total_score DESC
LIMIT 10;

-- D2. Same category as what the customer views most (random 10, like Tiki/Shopee)
SET @ma_kh = 100;
WITH favorite_category AS (
    SELECT sp.ma_dm
    FROM view_history vh JOIN san_pham sp ON vh.ma_sp = sp.ma_sp
    WHERE vh.ma_kh = @ma_kh
    GROUP BY sp.ma_dm
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
SELECT sp.*
FROM san_pham sp
JOIN favorite_category fc ON fc.ma_dm = sp.ma_dm
ORDER BY RAND()
LIMIT 10;

-- D3. Hybrid: favourite 3 categories, not yet bought, scored by rating + views + likes
-- (each signal is totalled in its own subquery first, so rows are not multiplied)
SET @ma_kh = 100;
WITH purchased AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
    WHERE hd.ma_kh = @ma_kh
),
favorite_category AS (
    SELECT sp.ma_dm, COUNT(*) AS weight
    FROM view_history vh JOIN san_pham sp ON vh.ma_sp = sp.ma_sp
    WHERE vh.ma_kh = @ma_kh
    GROUP BY sp.ma_dm
    ORDER BY COUNT(*) DESC
    LIMIT 3
),
rt AS (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp),
vw AS (SELECT ma_sp, COUNT(*) AS views FROM view_history GROUP BY ma_sp),
lk AS (SELECT ma_sp, COUNT(*) AS likes FROM product_like GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(COALESCE(rt.avg_rating, 4), 2) AS avg_rating,
       COALESCE(vw.views, 0) AS views,
       COALESCE(lk.likes, 0) AS likes,
       ROUND(COALESCE(rt.avg_rating, 4) * 10 + COALESCE(vw.views, 0) * 0.1 + COALESCE(lk.likes, 0) * 0.5, 1) AS score
FROM san_pham sp
JOIN favorite_category fc ON fc.ma_dm = sp.ma_dm
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
WHERE sp.ma_sp NOT IN (SELECT ma_sp FROM purchased)
ORDER BY score DESC
LIMIT 20;

-- D4. View for the whole shop: score = rating*10 + views*0.05 + likes*0.2 + comments*0.1
CREATE OR REPLACE VIEW vw_personalized_recommendation AS
SELECT sp.ma_sp, sp.ten_sp, sp.ma_dm,
       COALESCE(rt.avg_rating, 0) * 10
     + COALESCE(vw.views, 0)      * 0.05
     + COALESCE(lk.likes, 0)      * 0.2
     + COALESCE(cm.comments, 0)   * 0.1 AS recommendation_score
FROM san_pham sp
LEFT JOIN (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp) rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS views FROM view_history GROUP BY ma_sp) vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS likes FROM product_like GROUP BY ma_sp) lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS comments FROM comment GROUP BY ma_sp) cm ON cm.ma_sp = sp.ma_sp;

SELECT * FROM vw_personalized_recommendation
ORDER BY recommendation_score DESC
LIMIT 20;

-- =====================================================================
-- PART E. VIEWS FOR THE DEMO (Best seller / Top rating / Trending)
-- =====================================================================
CREATE OR REPLACE VIEW vw_best_seller AS
SELECT sp.ma_sp, sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
FROM chi_tiet_hoa_don ct JOIN san_pham sp ON sp.ma_sp = ct.MaSP
GROUP BY sp.ma_sp, sp.ten_sp;

CREATE OR REPLACE VIEW vw_top_rating AS
SELECT sp.ma_sp, sp.ten_sp, AVG(r.so_sao) AS avg_rating
FROM rating r JOIN san_pham sp ON sp.ma_sp = r.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp;

-- counts each source separately, so Views x Likes x Comments is never multiplied
CREATE OR REPLACE VIEW vw_trending AS
SELECT sp.ma_sp, sp.ten_sp,
       COALESCE(vw.n, 0) AS views, COALESCE(lk.n, 0) AS likes, COALESCE(cm.n, 0) AS comments
FROM san_pham sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS n FROM view_history GROUP BY ma_sp) vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS n FROM product_like GROUP BY ma_sp) lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS n FROM comment GROUP BY ma_sp) cm ON cm.ma_sp = sp.ma_sp;

SELECT * FROM vw_best_seller ORDER BY tong_ban DESC LIMIT 10;
SELECT * FROM vw_top_rating  ORDER BY avg_rating DESC LIMIT 10;
SELECT * FROM vw_trending    ORDER BY views DESC LIMIT 10;

-- =====================================================================
-- PART F. SENTIMENT (tables comment_sentiment / sentiment_keyword / product_insight come from ai-01-data.sql)
-- =====================================================================

-- F1. Every comment with its score
SELECT c.comment_id, c.ma_sp, c.noi_dung, cs.sentiment_score, cs.sentiment_label, cs.extracted_keyword
FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
WHERE c.comment_id > 60000;     -- the 11 hand-written comments

-- F2. Average sentiment per product (-1 .. +1)
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 3) AS avg_sentiment, COUNT(*) AS so_comment
FROM san_pham sp
JOIN comment c ON c.ma_sp = sp.ma_sp
JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY avg_sentiment DESC, so_comment DESC
LIMIT 10;

-- F3. Rating vs sentiment side by side (pre-aggregated, so neither is inflated)
WITH rs AS (SELECT ma_sp, AVG(so_sao) AS rating_score FROM rating GROUP BY ma_sp),
     cs AS (SELECT c.ma_sp, AVG(s.sentiment_score) AS sentiment_score
            FROM comment c JOIN comment_sentiment s ON s.comment_id = c.comment_id GROUP BY c.ma_sp)
SELECT sp.ma_sp, sp.ten_sp, ROUND(rs.rating_score, 2) AS rating_score, ROUND(cs.sentiment_score, 3) AS sentiment_score
FROM san_pham sp
LEFT JOIN rs ON rs.ma_sp = sp.ma_sp
LEFT JOIN cs ON cs.ma_sp = sp.ma_sp
ORDER BY sp.ma_sp
LIMIT 20;

-- F4. Why customers are unhappy: negative keywords
SELECT extracted_keyword, COUNT(*) AS frequency
FROM comment_sentiment
WHERE sentiment_label = 'Negative'
GROUP BY extracted_keyword
ORDER BY frequency DESC;

-- F5. Why customers like products: positive keywords
SELECT extracted_keyword, COUNT(*) AS frequency
FROM comment_sentiment
WHERE sentiment_label = 'Positive'
GROUP BY extracted_keyword
ORDER BY frequency DESC;

-- F6. Product insight table (for a dashboard)
SELECT sp.ma_sp, sp.ten_sp, pi.positive_comment, pi.negative_comment,
       ROUND(pi.avg_sentiment, 3) AS avg_sentiment, pi.main_positive_reason, pi.main_negative_reason
FROM product_insight pi
JOIN san_pham sp ON sp.ma_sp = pi.ma_sp
ORDER BY pi.avg_sentiment DESC
LIMIT 10;

-- F7. Customer liked product @ma_sp: suggest other products of the same brand
SET @ma_sp = 1;
SELECT sp.ma_sp, sp.ten_sp, sp.thuong_hieu, sp.gia
FROM san_pham sp
WHERE sp.thuong_hieu = (SELECT thuong_hieu FROM san_pham WHERE ma_sp = @ma_sp)
  AND sp.ma_sp <> @ma_sp
ORDER BY sp.ma_sp
LIMIT 10;

-- =====================================================================
-- PART G. FINAL SCORE + EXPLAINABLE RECOMMENDATION
-- 30% rating, 25% sentiment, 15% view, 15% like, 15% share (each source totalled FIRST, then joined)
-- =====================================================================

-- G1. Recommendation score (the sheet's weights)
WITH rating_summary AS (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp),
     comment_summary AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment
                         FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id GROUP BY c.ma_sp),
     like_summary AS (SELECT ma_sp, COUNT(*) AS total_like FROM product_like GROUP BY ma_sp),
     share_summary AS (SELECT ma_sp, COUNT(*) AS total_share FROM product_share GROUP BY ma_sp),
     view_summary AS (SELECT ma_sp, COUNT(*) AS total_view FROM view_history GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(COALESCE(r.avg_rating, 0), 2)    AS avg_rating,
       ROUND(COALESCE(c.avg_sentiment, 0), 3) AS avg_sentiment,
       COALESCE(l.total_like, 0)  AS total_like,
       COALESCE(sh.total_share, 0) AS total_share,
       COALESCE(v.total_view, 0)  AS total_view,
       ROUND(COALESCE(r.avg_rating, 0) * 30
           + COALESCE(c.avg_sentiment, 0) * 25
           + COALESCE(l.total_like, 0) * 0.15
           + COALESCE(sh.total_share, 0) * 0.15
           + COALESCE(v.total_view, 0) * 0.01, 1) AS recommendation_score
FROM san_pham sp
LEFT JOIN rating_summary r   ON r.ma_sp  = sp.ma_sp
LEFT JOIN comment_summary c  ON c.ma_sp  = sp.ma_sp
LEFT JOIN like_summary l     ON l.ma_sp  = sp.ma_sp
LEFT JOIN share_summary sh   ON sh.ma_sp = sp.ma_sp
LEFT JOIN view_summary v     ON v.ma_sp  = sp.ma_sp
ORDER BY recommendation_score DESC
LIMIT 10;

-- G2. Explainable: the reasons next to each recommended product (no row multiplication)
WITH rating_summary AS (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp),
     comment_summary AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment
                         FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id GROUP BY c.ma_sp),
     like_summary AS (SELECT ma_sp, COUNT(*) AS total_like FROM product_like GROUP BY ma_sp),
     share_summary AS (SELECT ma_sp, COUNT(*) AS total_share FROM product_share GROUP BY ma_sp)
SELECT sp.ten_sp,
       ROUND(r.avg_rating, 2)    AS rating,
       ROUND(c.avg_sentiment, 2) AS sentiment,
       l.total_like  AS likes,
       sh.total_share AS shares,
       pi.main_positive_reason AS ly_do_duoc_khen,
       CONCAT('Rating ', ROUND(r.avg_rating, 1), '/5, sentiment ', ROUND(c.avg_sentiment, 2),
              ', ', l.total_like, ' likes, ', sh.total_share, ' shares') AS explanation
FROM san_pham sp
JOIN rating_summary r  ON r.ma_sp  = sp.ma_sp
JOIN comment_summary c ON c.ma_sp  = sp.ma_sp
JOIN like_summary l    ON l.ma_sp  = sp.ma_sp
JOIN share_summary sh  ON sh.ma_sp = sp.ma_sp
LEFT JOIN product_insight pi ON pi.ma_sp = sp.ma_sp
ORDER BY r.avg_rating * 30 + c.avg_sentiment * 25 + l.total_like * 0.15 + sh.total_share * 0.15 DESC
LIMIT 10;
