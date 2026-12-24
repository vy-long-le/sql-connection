-- =====================================================================
-- SHEET 8 ("Sheet8"): sample data for Like, Rating and Share, and queries that avoid duplicated scores when joining several tables
-- Server: MySQL 8.4. Schema: db_ban_hang_ai. Needs db_ban_hang_ai-data.sql already loaded
-- (it already loads the sheet's sample likes 100001-100012, ratings 50001-50010, shares 30001-30008 and the 11 comments 60001-60011).
-- Run ONE statement at a time with Ctrl+Enter, or select a statement and run the selection.
-- Do not use Format first (the editor can send a wrong slice of text after formatting).
-- Titles are the sheet's own. "Sheet B24-B47" = the cell range in the xlsx.
-- The sheet is written in T-SQL. Converted: GETDATE() -> NOW(), ISNULL -> COALESCE, TOP n -> LIMIT n,
--   AVG(CAST(SoSao AS FLOAT)) -> AVG(so_sao) (MySQL's AVG already returns a decimal), and every name to snake_case:
--   ProductLike -> product_like (LikeID -> like_id), ProductShare -> product_share (ShareID -> share_id),
--   Rating -> rating (SoSao -> so_sao), Comment -> comment, CommentSentiment -> comment_sentiment,
--   ViewHistory -> view_history, SanPham -> san_pham (MaSP -> ma_sp, TenSP -> ten_sp).
-- Share ids: the sheet uses 1 to 8, but ids 1 to 30000 are taken by the generated shares, so your data uses 30001 to 30008.
-- Client character set must be utf8mb4 (Workbench is by default).
-- Tested on MariaDB 10.11 with your data. NOT RUN on MySQL 8.4 yet: test in Workbench.
-- The sheet's example numbers (4.8, 0.87, 168.7 ...) are illustrative. This file runs on your real data, so numbers differ.
-- =====================================================================
USE db_ban_hang_ai;

-- =====================================================================
-- 0. The Cartesian effect (Sheet B3-B22)
--    Requirement: joining Rating, Comment, Like and View of one product directly multiplies the rows
--    (the sheet's example: 100 x 200 x 500 x 1000), so every count and average is wrong.
--    Returns: for 4 products, the real count of each signal, and how many rows a direct join of
--    rating x comment x like x view would make. Each count is taken in its own subquery, so these counts are correct.
-- =====================================================================
SELECT sp.ma_sp, sp.ten_sp,
       (SELECT COUNT(*) FROM rating       r WHERE r.ma_sp = sp.ma_sp) AS ratings,
       (SELECT COUNT(*) FROM comment      c WHERE c.ma_sp = sp.ma_sp) AS comments,
       (SELECT COUNT(*) FROM product_like l WHERE l.ma_sp = sp.ma_sp) AS likes,
       (SELECT COUNT(*) FROM view_history v WHERE v.ma_sp = sp.ma_sp) AS views,
       (SELECT COUNT(*) FROM rating       r WHERE r.ma_sp = sp.ma_sp)
     * (SELECT COUNT(*) FROM comment      c WHERE c.ma_sp = sp.ma_sp)
     * (SELECT COUNT(*) FROM product_like l WHERE l.ma_sp = sp.ma_sp)
     * (SELECT COUNT(*) FROM view_history v WHERE v.ma_sp = sp.ma_sp) AS rows_if_joined_directly
FROM san_pham sp
WHERE sp.ma_sp IN (1, 2, 4, 10)          -- iPhone 16, Samsung Galaxy S24, AirPods Pro, Laptop XYZ
ORDER BY sp.ma_sp;

-- =====================================================================
-- 1. Thêm dữ liệu mẫu Like (Sheet B24-B47)
--    Requirement: 8 likes on iPhone 16 (product 1), 3 on Samsung S24 (product 2), 1 on Laptop XYZ (product 10).
--    Returns: the 12 sample likes (ids 100001 to 100012) counted per product. Expect 8, 3, 1.
--    Already loaded by db_ban_hang_ai-data.sql. The sheet's INSERT, in MySQL form (do NOT run it again, the ids exist):
--      INSERT INTO product_like VALUES (100001,1,1,NOW()), (100002,2,1,NOW()), ... (100012,12,10,NOW());
-- =====================================================================
SELECT ma_sp, COUNT(*) AS sample_likes
FROM product_like
WHERE like_id BETWEEN 100001 AND 100012
GROUP BY ma_sp
ORDER BY ma_sp;

-- =====================================================================
-- 2. Thêm dữ liệu Share (Sheet B50-B72)
--    Requirement: a ProductShare table and 8 sample shares: 5 on product 1, 2 on product 2, 1 on product 10.
--    Returns: the table definition, then the 8 sample shares (ids 30001 to 30008) counted per product. Expect 5, 2, 1.
--    The sheet's ids 1 to 8 are already used by generated shares, hence 30001 to 30008.
-- =====================================================================
SHOW CREATE TABLE product_share;

SELECT ma_sp, COUNT(*) AS sample_shares
FROM product_share
WHERE share_id BETWEEN 30001 AND 30008
GROUP BY ma_sp
ORDER BY ma_sp;

-- =====================================================================
-- 3. Thêm dữ liệu Rating (Sheet B74-B95)
--    Requirement: 10 sample ratings: iPhone 16 (5), Samsung S24 (3), Laptop XYZ (2).
--    Returns: the 10 sample ratings (ids 50001 to 50010) summarised per product.
--    Expect: product 1 = 5 ratings, average 4.8; product 2 = 3, average 3.67; product 10 = 2, average 1.5.
-- =====================================================================
SELECT sp.ma_sp, sp.ten_sp, COUNT(*) AS sample_ratings, ROUND(AVG(r.so_sao), 2) AS avg_stars
FROM rating r
JOIN san_pham sp ON sp.ma_sp = r.ma_sp
WHERE r.rating_id BETWEEN 50001 AND 50010
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY sp.ma_sp;

-- =====================================================================
-- 4. Truy vấn thống kê đúng (Sheet B97-B157)
--    Requirement: do not join the tables directly; aggregate each signal first.
--    The sheet gives only the WITH part of each summary. A SELECT is added to each, limited to the 4 demo products.
-- =====================================================================
-- 4a. Rating Summary (Sheet B101-B110)
WITH rating_summary AS (
    SELECT ma_sp, AVG(so_sao) AS avg_rating, COUNT(*) AS total_rating
    FROM rating
    GROUP BY ma_sp
)
SELECT * FROM rating_summary WHERE ma_sp IN (1, 2, 4, 10) ORDER BY ma_sp;

-- 4b. Comment Summary (Sheet B112-B127)
WITH comment_summary AS (
    SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment, COUNT(*) AS total_comment
    FROM comment c
    JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
    GROUP BY c.ma_sp
)
SELECT * FROM comment_summary WHERE ma_sp IN (1, 2, 4, 10) ORDER BY ma_sp;

-- 4c. Like Summary (Sheet B129-B137)
WITH like_summary AS (
    SELECT ma_sp, COUNT(*) AS total_like
    FROM product_like
    GROUP BY ma_sp
)
SELECT * FROM like_summary WHERE ma_sp IN (1, 2, 4, 10) ORDER BY ma_sp;

-- 4d. Share Summary (Sheet B139-B147)
WITH share_summary AS (
    SELECT ma_sp, COUNT(*) AS total_share
    FROM product_share
    GROUP BY ma_sp
)
SELECT * FROM share_summary WHERE ma_sp IN (1, 2, 4, 10) ORDER BY ma_sp;

-- 4e. View Summary (Sheet B149-B157)
WITH view_summary AS (
    SELECT ma_sp, COUNT(*) AS total_view
    FROM view_history
    GROUP BY ma_sp
)
SELECT * FROM view_summary WHERE ma_sp IN (1, 2, 4, 10) ORDER BY ma_sp;

-- =====================================================================
-- 5. Recommendation Score chuẩn hơn (Sheet B159-B264)
--    Requirement: score = 30% rating, 25% sentiment, 15% view, 15% like, 15% share, built from the summaries above.
-- =====================================================================
-- 5a. The sheet's query, converted (Sheet B172-B264). It multiplies by 30, 25, 0.15, 0.15 and 0.01, on raw counts.
--     Look at the result: views and likes are in the thousands, so they decide the ranking.
--     Those weights are not the 30/25/15/15/15 percentages in the sheet's own formula (see 5b).
WITH rating_summary AS (
    SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp
),
comment_summary AS (
    SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment
    FROM comment c JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
    GROUP BY c.ma_sp
),
like_summary  AS (SELECT ma_sp, COUNT(*) AS total_like  FROM product_like  GROUP BY ma_sp),
share_summary AS (SELECT ma_sp, COUNT(*) AS total_share FROM product_share GROUP BY ma_sp),
view_summary  AS (SELECT ma_sp, COUNT(*) AS total_view  FROM view_history  GROUP BY ma_sp)
SELECT sp.ma_sp,
       sp.ten_sp,
       COALESCE(r.avg_rating, 0)     AS avg_rating,
       COALESCE(c.avg_sentiment, 0)  AS avg_sentiment,
       COALESCE(l.total_like, 0)     AS total_like,
       COALESCE(sh.total_share, 0)   AS total_share,
       COALESCE(v.total_view, 0)     AS total_view,
       (
           COALESCE(r.avg_rating, 0)    * 30
         + COALESCE(c.avg_sentiment, 0) * 25
         + COALESCE(l.total_like, 0)    * 0.15
         + COALESCE(sh.total_share, 0)  * 0.15
         + COALESCE(v.total_view, 0)    * 0.01
       ) AS recommendation_score
FROM san_pham sp
LEFT JOIN rating_summary  r  ON sp.ma_sp = r.ma_sp
LEFT JOIN comment_summary c  ON sp.ma_sp = c.ma_sp
LEFT JOIN like_summary    l  ON sp.ma_sp = l.ma_sp
LEFT JOIN share_summary   sh ON sp.ma_sp = sh.ma_sp
LEFT JOIN view_summary    v  ON sp.ma_sp = v.ma_sp
ORDER BY recommendation_score DESC
LIMIT 10;                                 -- the sheet has no LIMIT; 500 rows would print

-- 5b. The same idea with the sheet's real weights: 30% rating, 25% sentiment, 15% view, 15% like, 15% share.
--     Each part is first scaled to 0..1, so no signal can outweigh the others:
--       rating / 5   |   (sentiment + 1) / 2   |   view, like, share divided by the largest value of any product.
--     Score is 0 to 100. This is my own change to the sheet's query, not the teacher's.
WITH rating_summary AS (
    SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp
),
comment_summary AS (
    SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment
    FROM comment c JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
    GROUP BY c.ma_sp
),
like_summary  AS (SELECT ma_sp, COUNT(*) AS total_like  FROM product_like  GROUP BY ma_sp),
share_summary AS (SELECT ma_sp, COUNT(*) AS total_share FROM product_share GROUP BY ma_sp),
view_summary  AS (SELECT ma_sp, COUNT(*) AS total_view  FROM view_history  GROUP BY ma_sp),
parts AS (
    SELECT sp.ma_sp, sp.ten_sp,
           COALESCE(r.avg_rating, 0)    AS avg_rating,
           COALESCE(c.avg_sentiment, 0) AS avg_sentiment,
           COALESCE(l.total_like, 0)    AS total_like,
           COALESCE(sh.total_share, 0)  AS total_share,
           COALESCE(v.total_view, 0)    AS total_view
    FROM san_pham sp
    LEFT JOIN rating_summary  r  ON sp.ma_sp = r.ma_sp
    LEFT JOIN comment_summary c  ON sp.ma_sp = c.ma_sp
    LEFT JOIN like_summary    l  ON sp.ma_sp = l.ma_sp
    LEFT JOIN share_summary   sh ON sp.ma_sp = sh.ma_sp
    LEFT JOIN view_summary    v  ON sp.ma_sp = v.ma_sp
)
SELECT ma_sp, ten_sp, avg_rating, avg_sentiment, total_like, total_share, total_view,
       ROUND(100 * (  0.30 * avg_rating / 5
                    + 0.25 * (avg_sentiment + 1) / 2
                    + 0.15 * total_view  / NULLIF(MAX(total_view)  OVER (), 0)
                    + 0.15 * total_like  / NULLIF(MAX(total_like)  OVER (), 0)
                    + 0.15 * total_share / NULLIF(MAX(total_share) OVER (), 0)), 2) AS recommendation_score
FROM parts
ORDER BY recommendation_score DESC
LIMIT 10;

-- =====================================================================
-- 6. Truy vấn Explainable AI (Sheet B267-B314)
--    Requirement: show the reasons next to the product: sentiment, rating, likes, shares.
--    The sheet's query joins Rating, ProductLike, ProductShare and Comment all at once, then uses COUNT(DISTINCT).
--    COUNT(DISTINCT) keeps the counts right, but the join first multiplies the rows.
--    On your real data iPhone 16 has 417 ratings x 417 likes x 783 shares x 75 comments, about 10 billion joined rows
--    (see section 0), so this query is NOT run on the real data.
--    6a runs the sheet's query on a small copy that holds only the sheet's own sample rows (throw-away schema sheet8_demo).
--    6b gives the same answer from separate summaries, and 6c runs 6b on the real data.
--    Select the block from "DROP SCHEMA" down to the last "USE db_ban_hang_ai;" and run it with Ctrl+Shift+Enter.
-- =====================================================================
DROP SCHEMA IF EXISTS sheet8_demo;
CREATE SCHEMA sheet8_demo CHARACTER SET utf8mb4;

CREATE TABLE sheet8_demo.san_pham          SELECT ma_sp, ten_sp FROM db_ban_hang_ai.san_pham WHERE ma_sp IN (1, 2, 10);
CREATE TABLE sheet8_demo.rating            SELECT * FROM db_ban_hang_ai.rating            WHERE rating_id  BETWEEN 50001  AND 50010;
CREATE TABLE sheet8_demo.product_like      SELECT * FROM db_ban_hang_ai.product_like      WHERE like_id    BETWEEN 100001 AND 100012;
CREATE TABLE sheet8_demo.product_share     SELECT * FROM db_ban_hang_ai.product_share     WHERE share_id   BETWEEN 30001  AND 30008;
CREATE TABLE sheet8_demo.comment           SELECT * FROM db_ban_hang_ai.comment           WHERE comment_id BETWEEN 60001  AND 60011;
CREATE TABLE sheet8_demo.comment_sentiment SELECT * FROM db_ban_hang_ai.comment_sentiment WHERE comment_id BETWEEN 60001  AND 60011;

-- 6a. The sheet's query (Sheet B269-B298), on the demo copy. Joined rows for iPhone 16: 5 x 8 x 5 x 5 = 1,000.
SELECT sp.ten_sp,
       ROUND(AVG(cs.sentiment_score), 2)  AS sentiment,
       AVG(r.so_sao)                      AS rating,
       COUNT(DISTINCT pl.like_id)         AS likes,
       COUNT(DISTINCT ps.share_id)        AS shares
FROM sheet8_demo.san_pham sp
LEFT JOIN sheet8_demo.rating            r  ON sp.ma_sp = r.ma_sp
LEFT JOIN sheet8_demo.product_like      pl ON sp.ma_sp = pl.ma_sp
LEFT JOIN sheet8_demo.product_share     ps ON sp.ma_sp = ps.ma_sp
LEFT JOIN sheet8_demo.comment           c  ON sp.ma_sp = c.ma_sp
LEFT JOIN sheet8_demo.comment_sentiment cs ON cs.comment_id = c.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY sp.ma_sp;

-- 6b. The same answer, each signal summed first (no multiplication), on the same demo copy. It must match 6a.
WITH rt AS (SELECT ma_sp, AVG(so_sao) AS rating FROM sheet8_demo.rating GROUP BY ma_sp),
     cm AS (SELECT c.ma_sp, ROUND(AVG(cs.sentiment_score), 2) AS sentiment
            FROM sheet8_demo.comment c JOIN sheet8_demo.comment_sentiment cs ON cs.comment_id = c.comment_id
            GROUP BY c.ma_sp),
     lk AS (SELECT ma_sp, COUNT(*) AS likes  FROM sheet8_demo.product_like  GROUP BY ma_sp),
     sh AS (SELECT ma_sp, COUNT(*) AS shares FROM sheet8_demo.product_share GROUP BY ma_sp)
SELECT sp.ten_sp, cm.sentiment, rt.rating, COALESCE(lk.likes, 0) AS likes, COALESCE(sh.shares, 0) AS shares
FROM sheet8_demo.san_pham sp
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN cm ON cm.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN sh ON sh.ma_sp = sp.ma_sp
ORDER BY sp.ma_sp;

DROP SCHEMA sheet8_demo;
USE db_ban_hang_ai;

-- 6c. The explainable query on the REAL data (all rows), summaries first, for the 4 demo products.
--     Reasons: rating, sentiment, likes, shares and the score from 5a, written as text for the demo.
WITH rt AS (SELECT ma_sp, AVG(so_sao) AS rating FROM rating GROUP BY ma_sp),
     cm AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS sentiment
            FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
            GROUP BY c.ma_sp),
     lk AS (SELECT ma_sp, COUNT(*) AS likes  FROM product_like  GROUP BY ma_sp),
     sh AS (SELECT ma_sp, COUNT(*) AS shares FROM product_share GROUP BY ma_sp)
SELECT sp.ten_sp,
       CONCAT('✓ Rating: ',    ROUND(COALESCE(rt.rating, 0), 1), '/5')   AS reason_rating,
       CONCAT('✓ Sentiment: ', ROUND(COALESCE(cm.sentiment, 0), 2))      AS reason_sentiment,
       CONCAT('✓ ', COALESCE(lk.likes, 0),  ' likes')                    AS reason_likes,
       CONCAT('✓ ', COALESCE(sh.shares, 0), ' shares')                   AS reason_shares
FROM san_pham sp
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN cm ON cm.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN sh ON sh.ma_sp = sp.ma_sp
WHERE sp.ma_sp IN (1, 2, 4, 10)
ORDER BY sp.ma_sp;
