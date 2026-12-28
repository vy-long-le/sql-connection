-- =====================================================================
-- SHEET 6 ("6- tạo bảng va du lieu vè phan "): create the tables and data for the sentiment + recommendation demo
-- Server: MySQL 8.4. Schema: db_ban_hang_ai. Needs 02_seed.sql already loaded
-- (it already creates product_share, sentiment_keyword, comment_sentiment, product_insight and fills them).
-- Run ONE statement at a time with Ctrl+Enter, or select a statement and run the selection.
-- Do not use Format first (the editor can send a wrong slice of text after formatting).
-- Titles are the sheet's own. "Sheet B84-B112" = the cell range in the xlsx.
-- The sheet is written in T-SQL. Converted: N'..' -> '..', NVARCHAR -> VARCHAR, IDENTITY -> AUTO_INCREMENT,
--   GETDATE() -> NOW(), TOP n -> LIMIT n, 'a' + b + 'c' -> CONCAT('a', b, 'c'), and every name to snake_case:
--   ProductShare -> product_share (ShareID -> share_id, MaKH -> ma_kh, MaSP -> ma_sp, ShareDate -> share_date)
--   CommentSentiment -> comment_sentiment (CommentID -> comment_id, SentimentScore -> sentiment_score, ...)
--   SentimentKeyword -> sentiment_keyword (KeywordID -> keyword_id, KeywordText -> keyword_text, ...)
--   ProductInsight -> product_insight (PositiveComment -> positive_comment, MainPositiveReason -> main_positive_reason, ...)
--   Comment -> comment, SanPham -> san_pham, NoiDung -> noi_dung, TenSP -> ten_sp, ThuongHieu -> thuong_hieu.
-- Client character set must be utf8mb4 (Workbench is by default). With the mysql command line add --default-character-set=utf8mb4.
-- Tested on MariaDB 10.11 with your data. NOT RUN on MySQL 8.4 yet: test in Workbench.
-- The sheet's example numbers (0.86, 4,200 comments ...) are invented. This file runs on your real data, so numbers differ.
-- =====================================================================
USE db_ban_hang_ai;

-- =====================================================================
-- 1. Bổ sung bảng Share (Sheet B6-B25)
--    Requirement: the diagram has Like, Comment, Rating, Share. Add a table for Share.
--    Returns: the table definition that already exists in your database, and its row count.
-- =====================================================================
SHOW CREATE TABLE product_share;

SELECT COUNT(*) AS share_rows, MIN(share_id) AS first_id, MAX(share_id) AS last_id FROM product_share;

SELECT * FROM product_share;

-- =====================================================================
-- 2. Bảng Sentiment kết quả AI (Sheet B27-B37)
--    Requirement: a table for the AI's result per comment: score, label, extracted keyword.
--    Returns: the existing definition and how many comments are scored.
-- =====================================================================
SHOW CREATE TABLE comment_sentiment;

SELECT COUNT(*) AS scored_comments FROM comment_sentiment;

SELECT * FROM comment_sentiment;

-- =====================================================================
-- 3. Bảng Keywords phục vụ AI (Sheet B39-B51)
--    Requirement: a keyword table that explains why a product is liked.
--    Returns: the existing definition.
-- =====================================================================
SHOW CREATE TABLE sentiment_keyword;

SELECT * FROM sentiment_keyword;

-- =====================================================================
-- 4. Dữ liệu từ điển cảm xúc (Sheet B53-B77)
--    Requirement: 13 words, 7 positive and 6 negative, each with a weight.
--    Returns: the dictionary. Expect 13 rows.
-- =====================================================================
SELECT keyword_id, keyword_text, category, weight
FROM sentiment_keyword
ORDER BY weight DESC, keyword_id;

-- =====================================================================
-- 5. Bổ sung dữ liệu comment thực tế (Sheet B80-B112)
--    Requirement: 11 hand-written comments: iPhone 16 (5), Samsung S24 (3), Laptop XYZ (3).
--    Returns: the 11 comments (ids 60001 to 60011) with the product name.
-- =====================================================================
SELECT c.comment_id, c.ma_kh, c.ma_sp, sp.ten_sp, c.noi_dung
FROM comment c
JOIN san_pham sp ON sp.ma_sp = c.ma_sp
WHERE c.comment_id BETWEEN 60001 AND 60011
ORDER BY c.comment_id;

-- =====================================================================
-- 6. Sinh kết quả Sentiment (Sheet B114-B134)
--    Requirement: match every comment against the dictionary and write one score + label + keyword per comment.
--    The sheet joins comment to keyword with LIKE. Preview of that join (first 10 rows, it writes nothing):
-- =====================================================================
SELECT c.comment_id, k.weight AS sentiment_score, k.category AS sentiment_label, k.keyword_text AS extracted_keyword
FROM comment c
JOIN sentiment_keyword k
  ON BINARY LOWER(c.noi_dung) LIKE BINARY CONCAT('%', k.keyword_text, '%')   -- exact, accent-sensitive match
ORDER BY c.comment_id
LIMIT 10;

-- 6b. Check of the sheet's join. The sheet's join makes one row per (comment, matching word):
--     - a comment with two dictionary words would make two rows and break the primary key comment_id;
--     - a comment with no word is dropped, so it is never scored (your table scores it Neutral, 0).
--     Expect: matched_rows = comments_with_a_word (no comment here has two words), and neutral_comments = the rest.
SELECT (SELECT COUNT(*) FROM comment) AS total_comments,
       COUNT(*)                       AS matched_rows,
       COUNT(DISTINCT c.comment_id)   AS comments_with_a_word,
       (SELECT COUNT(*) FROM comment) - COUNT(DISTINCT c.comment_id) AS neutral_comments
FROM comment c
JOIN sentiment_keyword k
  ON BINARY LOWER(c.noi_dung) LIKE BINARY CONCAT('%', k.keyword_text, '%');

-- 6c. Your table, filled by the data script: the strongest word wins, no word = Neutral. Label counts:
SELECT sentiment_label, COUNT(*) AS comments
FROM comment_sentiment
GROUP BY sentiment_label
ORDER BY comments DESC;

-- Reference only, do NOT run (it is how comment_sentiment was filled, in 02_seed.sql):
--   INSERT INTO comment_sentiment (comment_id, sentiment_score, sentiment_label, extracted_keyword)
--   SELECT c.comment_id, COALESCE(m.weight, 0), COALESCE(m.category, 'Neutral'), m.keyword_text
--   FROM comment c
--   LEFT JOIN (SELECT c2.comment_id, k.keyword_text, k.category, k.weight,
--                     ROW_NUMBER() OVER (PARTITION BY c2.comment_id ORDER BY ABS(k.weight) DESC, k.keyword_id) AS rn
--              FROM comment c2 JOIN sentiment_keyword k
--                ON BINARY LOWER(c2.noi_dung) LIKE BINARY CONCAT('%', k.keyword_text, '%')) m
--          ON m.comment_id = c.comment_id AND m.rn = 1;

-- =====================================================================
-- 7. Kết quả minh họa (Sheet B138-B151)
--    Requirement: SELECT * FROM CommentSentiment. The sheet shows 4 rows with comment, score, label.
--    Returns: those 4 comments. Expect 0.8 Positive, 0.8 Positive, -0.5 Negative, -1 Negative.
-- =====================================================================
SELECT c.noi_dung AS comment, cs.sentiment_score AS score, cs.sentiment_label AS label
FROM comment_sentiment cs
JOIN comment c ON c.comment_id = cs.comment_id
WHERE cs.comment_id IN (60001, 60002, 60006, 60010)    -- "Pin rất trâu", "Camera rất đẹp", "Máy hơi nóng", "Khá thất vọng"
ORDER BY cs.comment_id;

-- =====================================================================
-- 8. Top sản phẩm được yêu thích nhất (Sheet B153-B175)
--    Requirement: average sentiment per product, best first.
--    Returns: 8a the 10 best products; 8b the 4 products in the sheet's example (its numbers 0.86 / 0.82 / 0.41 / -0.88 are invented).
-- =====================================================================
-- 8a
SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 2) AS avg_sentiment, COUNT(*) AS comments
FROM san_pham sp
JOIN comment c            ON sp.ma_sp = c.ma_sp
JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY avg_sentiment DESC, comments DESC
LIMIT 10;

-- 8b
SELECT sp.ten_sp, ROUND(AVG(cs.sentiment_score), 2) AS avg_sentiment, COUNT(*) AS comments
FROM san_pham sp
JOIN comment c            ON sp.ma_sp = c.ma_sp
JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
WHERE sp.ma_sp IN (1, 4, 2, 10)          -- iPhone 16, AirPods Pro, Samsung Galaxy S24, Laptop XYZ
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY avg_sentiment DESC;

-- =====================================================================
-- 9. AI tìm nguyên nhân khách hàng thích sản phẩm (Sheet B177-B203)
--    Requirement: which positive words appear most.
--    Returns: positive keywords by frequency. The sheet's conclusion (camera, battery, smooth) comes from these words.
-- =====================================================================
SELECT extracted_keyword, COUNT(*) AS frequency
FROM comment_sentiment
WHERE sentiment_label = 'Positive'
GROUP BY extracted_keyword
ORDER BY frequency DESC;

-- =====================================================================
-- 10. AI tìm nguyên nhân khách hàng không hài lòng (Sheet B206-B232)
--     Requirement: which negative words appear most.
--     Returns: negative keywords by frequency.
--     Note: only 10 distinct comment sentences are generated, so one word ("nóng") is almost all of the negatives.
-- =====================================================================
SELECT extracted_keyword, COUNT(*) AS frequency
FROM comment_sentiment
WHERE sentiment_label = 'Negative'
GROUP BY extracted_keyword
ORDER BY frequency DESC;

-- =====================================================================
-- 11. Bảng AI Product Insight (Sheet B234-B252)
--     Requirement: a dashboard table: positive count, negative count, average sentiment, main positive and negative reason.
--     Returns: the existing definition and its row count (one row per product, expect 500).
-- =====================================================================
SHOW CREATE TABLE product_insight;

SELECT COUNT(*) AS insight_rows FROM product_insight;

SELECT * FROM product_insight;

-- Query used by the website:
SELECT sp.ten_sp, pi.*
FROM product_insight pi
  JOIN san_pham sp ON sp.ma_sp = pi.ma_sp
ORDER BY pi.positive_comment DESC
LIMIT 10;

-- =====================================================================
-- 12. Sinh dữ liệu Insight (Sheet B254-B269)
--     Requirement: the sheet types one row by hand for iPhone 16: 4,200 positive, 210 negative, 0.87, 'Pin trâu', 'Giá cao'.
--     Returns: that typed row next to the row computed from the real comments. They differ on purpose:
--     the sheet's numbers are invented, and 'Giá cao' is not a word in the sentiment dictionary.
-- =====================================================================
SELECT 'sheet example' AS source, 1 AS ma_sp, 4200 AS positive_comment, 210 AS negative_comment,
       0.87 AS avg_sentiment, 'Pin trâu' AS main_positive_reason, 'Giá cao' AS main_negative_reason
UNION ALL
SELECT 'computed from data', ma_sp, positive_comment, negative_comment,
       ROUND(avg_sentiment, 2), main_positive_reason, main_negative_reason
FROM product_insight
WHERE ma_sp = 1;

-- Reference only, do NOT run (it would overwrite the computed row for iPhone 16 with the sheet's invented numbers):
--   INSERT INTO product_insight VALUES (1, 4200, 210, 0.87, 'Pin trâu', 'Giá cao')
--   ON DUPLICATE KEY UPDATE positive_comment = VALUES(positive_comment), negative_comment = VALUES(negative_comment),
--                           avg_sentiment = VALUES(avg_sentiment), main_positive_reason = VALUES(main_positive_reason),
--                           main_negative_reason = VALUES(main_negative_reason);

-- =====================================================================
-- 13. Recommendation dựa trên cảm xúc (Sheet B271-B306)
--     Requirement: customer A bought iPhone 16, rated 5 stars, wrote "Pin rất trâu". The AI infers good battery,
--     Apple, high-end, and recommends other Apple products.
--     Returns: 13a the sheet's query (T-SQL TOP 10 -> LIMIT 10); 13b the same idea driven by the customer's own positive comments.
--     The sheet's answer lists Macbook Air and MagSafe Charger, but san_pham has only 4 Apple products
--     (iPhone 16, iPhone 15, AirPods Pro, Apple Watch Ultra), so 13a returns 3 rows.
-- =====================================================================
-- 13a
SELECT sp.*
FROM san_pham sp
WHERE sp.thuong_hieu = 'Apple'
  AND sp.ma_sp <> 1
LIMIT 10;

-- 13b  Start from the sheet's customer A: comment 60001 ("Pin rất trâu", positive) on product 1 (iPhone 16, Apple).
--      Recommend other products of that brand, best sentiment first
--      (needs product_insight; products with fewer than 20 non-neutral comments are skipped).
SELECT sp.ma_sp, sp.ten_sp, sp.thuong_hieu, ROUND(pi.avg_sentiment, 2) AS avg_sentiment
FROM san_pham sp
JOIN product_insight pi ON pi.ma_sp = sp.ma_sp
WHERE sp.thuong_hieu IN (SELECT sp2.thuong_hieu
                         FROM comment c
                         JOIN comment_sentiment cs ON cs.comment_id = c.comment_id
                         JOIN san_pham sp2         ON sp2.ma_sp = c.ma_sp
                         WHERE c.comment_id = 60001 AND cs.sentiment_label = 'Positive')
  AND sp.ma_sp NOT IN (SELECT c.ma_sp FROM comment c WHERE c.comment_id = 60001)
  AND pi.positive_comment + pi.negative_comment >= 20
ORDER BY pi.avg_sentiment DESC
LIMIT 10;

-- =====================================================================
-- 14. Truy vấn "AI Recommendation giải thích được" (Sheet B308-B330)
--     Requirement: recommend by average sentiment and show WHY (Explainable AI Recommendation).
--     Returns: 14a the sheet's query; 14b the explanation lines built from product_insight.
-- =====================================================================
-- 14a  (T-SQL TOP -> LIMIT; the sheet has no limit, 500 rows would print, so LIMIT 10 is added)
SELECT sp.ten_sp, pi.avg_sentiment, pi.main_positive_reason
FROM product_insight pi
JOIN san_pham sp ON pi.ma_sp = sp.ma_sp
ORDER BY pi.avg_sentiment DESC
LIMIT 10;

-- 14b  Reason text. "Positive share" = positive / (positive + negative), neutral comments are not counted.
--      Products with fewer than 20 non-neutral comments are skipped, so a tiny sample cannot win.
SELECT sp.ten_sp                                                       AS product,
       ROUND(pi.avg_sentiment, 2)                                      AS avg_sentiment,
       CONCAT('✓ Rated highly (average sentiment ', ROUND(pi.avg_sentiment, 2), ')')   AS reason_1,
       CONCAT('✓ Customers praise: ', COALESCE(pi.main_positive_reason, 'n/a'))         AS reason_2,
       CONCAT('✓ Positive share ',
              ROUND(100 * pi.positive_comment / (pi.positive_comment + pi.negative_comment)), '%') AS reason_3
FROM product_insight pi
JOIN san_pham sp ON sp.ma_sp = pi.ma_sp
WHERE pi.positive_comment + pi.negative_comment >= 20
ORDER BY pi.avg_sentiment DESC, sp.ma_sp
LIMIT 5;

-- =====================================================================
-- OPTIONAL. The sheet's CREATE TABLE statements from scratch, in a throw-away schema (sections 1 to 4 and 11)
--   Run it to show the teacher the sheet's DDL working. It does not touch db_ban_hang_ai and drops itself at the end.
--   Select the whole block and run it with Ctrl+Shift+Enter.
-- =====================================================================
DROP SCHEMA IF EXISTS sheet6_demo;
CREATE SCHEMA sheet6_demo CHARACTER SET utf8mb4;
USE sheet6_demo;

CREATE TABLE product_share (
    share_id   BIGINT PRIMARY KEY,
    ma_kh      INT,
    ma_sp      INT,
    share_date DATETIME
);

CREATE TABLE comment_sentiment (
    comment_id         BIGINT PRIMARY KEY,
    sentiment_score    FLOAT,
    sentiment_label    VARCHAR(20),
    extracted_keyword  VARCHAR(100)
);

CREATE TABLE sentiment_keyword (
    keyword_id   INT AUTO_INCREMENT PRIMARY KEY,      -- T-SQL "INT IDENTITY" has no key in the sheet; a key is needed for AUTO_INCREMENT
    keyword_text VARCHAR(100),
    category     VARCHAR(50),
    weight       FLOAT
);

INSERT INTO sentiment_keyword (keyword_text, category, weight) VALUES
 ('tốt','Positive',0.8), ('đẹp','Positive',0.8), ('mượt','Positive',0.7), ('nhanh','Positive',0.7),
 ('hài lòng','Positive',1), ('trâu','Positive',0.8), ('đáng mua','Positive',0.9),
 ('nóng','Negative',-0.5), ('lỗi','Negative',-0.9), ('tệ','Negative',-0.8),
 ('lag','Negative',-0.7), ('đơ','Negative',-0.8), ('thất vọng','Negative',-1);

CREATE TABLE product_insight (
    ma_sp                INT PRIMARY KEY,
    positive_comment     INT,
    negative_comment     INT,
    avg_sentiment        FLOAT,
    main_positive_reason VARCHAR(100),
    main_negative_reason VARCHAR(100)
);

INSERT INTO product_insight VALUES (1, 4200, 210, 0.87, 'Pin trâu', 'Giá cao');

SELECT 'sentiment_keyword' AS tbl, COUNT(*) AS cnt FROM sentiment_keyword      -- 13
UNION ALL SELECT 'product_insight', COUNT(*) FROM product_insight;             -- 1

DROP SCHEMA sheet6_demo;
USE db_ban_hang_ai;
