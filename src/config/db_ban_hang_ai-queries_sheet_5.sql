-- =====================================================================
-- SHEET 5 ("5_Phan tich cam xuc"): Sentiment Analysis for Recommendation System
-- Server: MySQL 8.4. Schema: db_ban_hang_ai. Needs db_ban_hang_ai-data.sql already loaded.
-- Run ONE statement at a time with Ctrl+Enter (a SET line and its query together with Ctrl+Shift+Enter).
-- Titles are the sheet's own. "Sheet B101-B166" = the cell range in the xlsx.
-- The sheet is written in T-SQL. Converted: N'..' -> '..', TOP n -> LIMIT n, CommentID -> comment_id,
--   NoiDung -> noi_dung, SoSao -> so_sao, NVARCHAR -> VARCHAR, CREATE OR ALTER -> CREATE OR REPLACE.
-- Two tables hold sentiment here:
--   comment_sentiment       = your existing table (30,011 comments scored, with an extra extracted_keyword column).
--                             Sections 5 to 9 use it.
--   comment_sentiment_rule  = new table with the sheet's 3 columns, filled by the sheet's own rules (sections 3 and 4).
-- Sentiment scale (Sheet B42-B48): -1 very negative, 0 neutral, +1 very positive.
-- NOT RUN YET on MySQL: test in Workbench.
-- =====================================================================
USE db_ban_hang_ai;

-- =====================================================================
-- 1. AI phân tích cảm xúc là gì? (Sheet B14-B48)
--    Requirement: a comment and its stars become a sentiment score (examples: "Pin rất trâu" 5 stars = positive).
--    Returns: the 11 hand-written comments with their score and label.
-- =====================================================================
SELECT c.comment_id, c.ma_sp, c.noi_dung,
       cs.sentiment_score, cs.sentiment_label
FROM comment c
JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
WHERE c.comment_id > 60000        -- the hand-written comments; the others are generated
ORDER BY c.comment_id;

-- =====================================================================
-- 2. Dữ liệu trong CSDL hiện tại (Sheet B52-B85)
--    Requirement: sentiment analysis takes Comment + Rating + Like + View.
--    Returns: how many of each signal the 10 most commented products have.
--    Each signal is counted in its own CTE, so the counts are not multiplied.
-- =====================================================================
WITH cm AS (SELECT ma_sp, COUNT(*) AS comments FROM comment      GROUP BY ma_sp),
     rt AS (SELECT ma_sp, COUNT(*) AS ratings,  ROUND(AVG(so_sao), 2) AS avg_stars FROM rating GROUP BY ma_sp),
     lk AS (SELECT ma_sp, COUNT(*) AS likes    FROM product_like  GROUP BY ma_sp),
     vw AS (SELECT ma_sp, COUNT(*) AS views    FROM view_history  GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       COALESCE(cm.comments, 0) AS comments,
       COALESCE(rt.ratings, 0)  AS ratings,
       rt.avg_stars,
       COALESCE(lk.likes, 0)    AS likes,
       COALESCE(vw.views, 0)    AS views
FROM san_pham sp
LEFT JOIN cm ON cm.ma_sp = sp.ma_sp
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
ORDER BY comments DESC, sp.ma_sp
LIMIT 10;

-- =====================================================================
-- 3. Tạo bảng lưu kết quả Sentiment (Sheet B89-B96)
--    Requirement: CommentSentiment(CommentID PK, SentimentScore FLOAT, SentimentLabel).
--    Your existing comment_sentiment already holds 30,011 rows, so the sheet's table gets a new name here.
--    DROP first makes this block safe to run again.
-- =====================================================================
DROP TABLE IF EXISTS comment_sentiment_rule;
CREATE TABLE comment_sentiment_rule (
    comment_id      BIGINT PRIMARY KEY,
    sentiment_score FLOAT,
    sentiment_label VARCHAR(20)
);

-- =====================================================================
-- 4. Rule-based Sentiment (Demo đồ án) (Sheet B101-B166)
--    Requirement: classify each comment by keywords: positive (tốt, đẹp, trâu, nhanh, mượt, hài lòng, đáng mua),
--    negative (tệ, lag, nóng, lỗi, thất vọng, hỏng). Score per word as in the sheet's CASE.
--    CONVERT(LOWER(...) USING utf8mb4) COLLATE utf8mb4_bin makes the match exact: lower-case, and accents count.
--    Without it, the default collation ignores accents and could match another word.
--    The CONVERT is needed because noi_dung is utf8mb3 (from NVARCHAR) and utf8mb4_bin is not valid for it directly (error 1253).
--    Two label lines are added: the sheet's label CASE has no 'trâu' and no 'nóng', so "Pin rất trâu"
--    would score +0.8 but be labelled Neutral. The word list at B105-B122 also has nhanh, mượt, đáng mua,
--    lag and hỏng, which the CASE does not use; they stay Neutral here, exactly as the sheet writes it.
-- =====================================================================
INSERT INTO comment_sentiment_rule (comment_id, sentiment_score, sentiment_label)
SELECT comment_id,
       CASE
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%tốt%'       THEN 0.8
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%đẹp%'       THEN 0.8
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%hài lòng%'  THEN 0.9
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%trâu%'      THEN 0.8
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%tệ%'        THEN -0.8
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%nóng%'      THEN -0.4
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%lỗi%'       THEN -0.9
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%thất vọng%' THEN -1
           ELSE 0
       END,
       CASE
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%tốt%'       THEN 'Positive'
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%đẹp%'       THEN 'Positive'
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%hài lòng%'  THEN 'Positive'
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%trâu%'      THEN 'Positive'   -- added, see note above
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%tệ%'        THEN 'Negative'
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%nóng%'      THEN 'Negative'   -- added, see note above
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%lỗi%'       THEN 'Negative'
           WHEN CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%thất vọng%' THEN 'Negative'
           ELSE 'Neutral'
       END
FROM comment;

SELECT * FROM comment_sentiment_rule;

-- 4b. How the sheet's rule compares with your existing comment_sentiment
--     (rows = the rule's label, columns = the existing label)
SELECT r.sentiment_label AS rule_label, cs.sentiment_label AS existing_label, COUNT(*) AS so_comment
FROM comment_sentiment_rule r
JOIN comment_sentiment cs ON cs.comment_id = r.comment_id
GROUP BY r.sentiment_label, cs.sentiment_label
ORDER BY so_comment DESC;

-- 4c. The weakness of "first word wins": the sheet's own example, a mixed comment (Sheet B203, "Máy đẹp nhưng nóng")
SELECT t.noi_dung,
       CASE WHEN CONVERT(LOWER(t.noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%đẹp%' THEN 0.8
            WHEN CONVERT(LOWER(t.noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%nóng%' THEN -0.4
            ELSE 0 END AS score_by_the_rule
FROM (SELECT 'Máy đẹp nhưng nóng' AS noi_dung) t;     -- gives 0.8: "đẹp" matches first, "nóng" is never looked at

-- =====================================================================
-- 5. Tính điểm cảm xúc từng sản phẩm (Sheet B170-B192)
--    Requirement: AVG(SentimentScore) per product, best first. Sheet example: AirPods Pro 0.88 ... Laptop XYZ -0.22.
--    Uses your existing comment_sentiment.
-- =====================================================================
-- 5a. Best 10
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 3) AS avg_sentiment, COUNT(*) AS so_comment
FROM san_pham sp
JOIN comment c ON sp.ma_sp = c.ma_sp
JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY avg_sentiment DESC
LIMIT 10;

-- 5b. Worst 5 (the sheet's last row is a negative product, Laptop XYZ)
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 3) AS avg_sentiment, COUNT(*) AS so_comment
FROM san_pham sp
JOIN comment c ON sp.ma_sp = c.ma_sp
JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY avg_sentiment ASC
LIMIT 5;

-- =====================================================================
-- 6. Kết hợp Rating và Sentiment (Sheet B195-B240)
--    Requirement: stars alone are not enough ("Máy đẹp nhưng nóng", 5 stars but sentiment 0.2).
--    Returns: RatingScore next to SentimentScore per product.
--    Change from the sheet: the sheet joins Rating and Comment together, so each rating row repeats once per
--    comment and the averages are distorted. Here each average is computed in its own CTE.
-- =====================================================================
-- 6a. Rating and sentiment side by side
WITH rs AS (SELECT ma_sp, AVG(so_sao) AS rating_score FROM rating GROUP BY ma_sp),
     ss AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS sentiment_score
            FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
            GROUP BY c.ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(rs.rating_score, 2)    AS rating_score,
       ROUND(ss.sentiment_score, 3) AS sentiment_score
FROM san_pham sp
LEFT JOIN rs ON rs.ma_sp = sp.ma_sp
LEFT JOIN ss ON ss.ma_sp = sp.ma_sp
ORDER BY sp.ma_sp
LIMIT 20;

-- 6b. The sheet's point: good stars, weak comments (rating 4 or more, sentiment under 0.4), 10 weakest
WITH rs AS (SELECT ma_sp, AVG(so_sao) AS rating_score FROM rating GROUP BY ma_sp),
     ss AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS sentiment_score
            FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
            GROUP BY c.ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(rs.rating_score, 2)    AS rating_score,
       ROUND(ss.sentiment_score, 3) AS sentiment_score
FROM san_pham sp
JOIN rs ON rs.ma_sp = sp.ma_sp
JOIN ss ON ss.ma_sp = sp.ma_sp
WHERE rs.rating_score >= 4 AND ss.sentiment_score < 0.4
ORDER BY ss.sentiment_score
LIMIT 10;

-- =====================================================================
-- 7. Sentiment Recommendation Score (Sheet B244-B295)
--    Requirement: 40% Rating, 30% Sentiment, 15% Like, 10% View, 5% Comment.
--    Change from the sheet: every signal is totalled in its own CTE (the sheet joins them all, which
--    multiplies rows and needs COUNT(DISTINCT ...) to repair it).
-- =====================================================================
-- 7a. The sheet's formula exactly: rating*0.4 + sentiment*5*0.3 + likes*0.15 + views*0.0001 + comments*0.05
--     Note the scales differ: rating is about 4, but likes are in the tens, so likes decide the order.
WITH rt AS (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp),
     ss AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment, COUNT(*) AS comments
            FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id GROUP BY c.ma_sp),
     lk AS (SELECT ma_sp, COUNT(*) AS likes FROM product_like GROUP BY ma_sp),
     vw AS (SELECT ma_sp, COUNT(*) AS views FROM view_history GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND( COALESCE(rt.avg_rating, 0)    * 0.4
            + COALESCE(ss.avg_sentiment, 0) * 5 * 0.3
            + COALESCE(lk.likes, 0)         * 0.15
            + COALESCE(vw.views, 0)         * 0.0001
            + COALESCE(ss.comments, 0)      * 0.05, 2) AS recommendation_score
FROM san_pham sp
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN ss ON ss.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
ORDER BY recommendation_score DESC
LIMIT 10;

-- 7b. Same weights (40/30/15/10/5), but every signal scaled to 0..1 first, so the weights mean what they say:
--     rating/5, (sentiment+1)/2, and likes, views, comments divided by the best product's count
WITH rt AS (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp),
     ss AS (SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment, COUNT(*) AS comments
            FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id GROUP BY c.ma_sp),
     lk AS (SELECT ma_sp, COUNT(*) AS v FROM product_like GROUP BY ma_sp),
     vw AS (SELECT ma_sp, COUNT(*) AS v FROM view_history GROUP BY ma_sp)
SELECT sp.ma_sp, sp.ten_sp,
       ROUND(100 * ( 0.40 * COALESCE(rt.avg_rating, 0) / 5
                   + 0.30 * (COALESCE(ss.avg_sentiment, 0) + 1) / 2
                   + 0.15 * COALESCE(lk.v, 0)       / (SELECT MAX(v) FROM lk)
                   + 0.10 * COALESCE(vw.v, 0)       / (SELECT MAX(v) FROM vw)
                   + 0.05 * COALESCE(ss.comments, 0) / (SELECT MAX(comments) FROM ss) ), 1) AS recommendation_score
FROM san_pham sp
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN ss ON ss.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
ORDER BY recommendation_score DESC
LIMIT 10;

-- =====================================================================
-- 8. Phân tích nguyên nhân khách hàng không hài lòng (Sheet B299-B328)
--    Requirement: not only a score, also the reasons. Sheet example: nóng 1500, lỗi 1200, lag 800;
--    "72% of negative feedback is about: hot device, software bugs, slow performance".
-- =====================================================================
-- 8a. The sheet's query: comments containing nóng, tệ or lỗi, grouped by the full text
SELECT noi_dung, COUNT(*) AS so_lan
FROM comment
WHERE CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%nóng%'
   OR CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%tệ%'
   OR CONVERT(LOWER(noi_dung) USING utf8mb4) COLLATE utf8mb4_bin LIKE '%lỗi%'
GROUP BY noi_dung
ORDER BY so_lan DESC;

-- 8b. The sheet's result table: one row per complaint keyword, with its share of all negative comments.
--     (Your generated data has almost only "nóng"; lag, lỗi and thất vọng appear once each.)
SELECT extracted_keyword AS tu_khoa,
       COUNT(*) AS so_lan,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS phan_tram
FROM comment_sentiment
WHERE sentiment_label = 'Negative'
GROUP BY extracted_keyword
ORDER BY so_lan DESC;

-- =====================================================================
-- 9. Recommendation theo cảm xúc người dùng (Sheet B332-B350)
--    Requirement: customer A usually reviews positively (iPhone, AirPods, Apple Watch). Find other products of the
--    same brand (Apple) and suggest them (Apple Watch Ultra, AirPods Pro 2, MacBook Air M4).
--    "Positive" here = a rating of 4 or 5 stars, or a comment labelled Positive.
-- =====================================================================
-- 9a. The brand this customer is positive about most, and that brand's products the customer has not bought,
--     best sentiment first
SET @ma_kh = 327;     -- rated 3 Apple products 4+ stars and bought 3 of the 4 (customer 100 bought all 4, so 9b returns nothing)
WITH positive_products AS (
    SELECT ma_sp FROM rating  WHERE ma_kh = @ma_kh AND so_sao >= 4
    UNION ALL
    SELECT c.ma_sp
    FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
    WHERE c.ma_kh = @ma_kh AND cs.sentiment_label = 'Positive'
),
favorite_brand AS (
    SELECT sp.thuong_hieu, COUNT(*) AS so_lan_tich_cuc
    FROM positive_products pp JOIN san_pham sp ON sp.ma_sp = pp.ma_sp
    GROUP BY sp.thuong_hieu
    ORDER BY COUNT(*) DESC, sp.thuong_hieu
    LIMIT 1
),
purchased AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    WHERE hd.ma_kh = @ma_kh
),
ss AS (
    SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment
    FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
    GROUP BY c.ma_sp
)
SELECT sp.ma_sp, sp.ten_sp, sp.thuong_hieu, sp.gia, ROUND(ss.avg_sentiment, 3) AS avg_sentiment
FROM san_pham sp
JOIN favorite_brand fb ON fb.thuong_hieu = sp.thuong_hieu
LEFT JOIN ss ON ss.ma_sp = sp.ma_sp
WHERE sp.ma_sp NOT IN (SELECT ma_sp FROM purchased)
ORDER BY ss.avg_sentiment DESC
LIMIT 10;

-- 9b. The sheet's Apple example directly: Apple products the customer has not bought, best sentiment first
SET @ma_kh = 327;     -- rated 3 Apple products 4+ stars and bought 3 of the 4 (customer 100 bought all 4, so 9b returns nothing)
WITH purchased AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    WHERE hd.ma_kh = @ma_kh
),
ss AS (
    SELECT c.ma_sp, AVG(cs.sentiment_score) AS avg_sentiment
    FROM comment c JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
    GROUP BY c.ma_sp
)
SELECT sp.ma_sp, sp.ten_sp, sp.gia, ROUND(ss.avg_sentiment, 3) AS avg_sentiment
FROM san_pham sp
LEFT JOIN ss ON ss.ma_sp = sp.ma_sp
WHERE sp.thuong_hieu = 'Apple'
  AND sp.ma_sp NOT IN (SELECT ma_sp FROM purchased)
ORDER BY ss.avg_sentiment DESC;
