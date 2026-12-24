-- =====================================================================
-- SHEET 4 ("4_ca nhan hoa"): Tạo truy vấn gợi ý sản phẩm cá nhân hóa (Personalized Recommendation)
-- Server: MySQL 8.4. Schema: db_ban_hang_ai. Needs db_ban_hang_ai-data.sql already loaded.
-- Run ONE statement at a time with Ctrl+Enter (the SET line and its query together with Ctrl+Shift+Enter).
-- Titles are the sheet's own. "Sheet B20-B69" = the cell range in the xlsx.
-- The sheet is written in T-SQL (SQL Server). Converted here: TOP n -> LIMIT n, ISNULL -> COALESCE,
--   NEWID() -> RAND(), DECLARE @x -> SET @x, CREATE OR ALTER VIEW -> CREATE OR REPLACE VIEW,
--   table names -> yours (HoaDon hoa_don, ViewHistory view_history, ProductLike product_like,
--   Rating rating, Comment comment, SanPham san_pham, MaDM ma_dm, SoSao so_sao).
-- Weights from the sheet (Sheet B4-B9): purchase 40, view 20, like 20, rating 10, comment 10.
-- Several queries repeat sheet 3; that is noted on each. NOT RUN YET on MySQL: test in Workbench.
-- =====================================================================
USE db_ban_hang_ai;

-- =====================================================================
-- Cách 1: Personalized Recommendation đơn giản (Sheet B20-B69)
--   Requirement: score every product the customer touched by behaviour (40/20/20/10/10).
--   Returns: the products this customer is most interested in, highest TotalScore first.
--   Same idea as sheet 3, section 9a, but this one also counts likes.
-- =====================================================================
SET @ma_kh = 100;
WITH user_interest AS (
    SELECT ct.MaSP AS ma_sp, 40 AS score
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
    WHERE hd.ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 20 FROM view_history WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 20 FROM product_like WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM rating       WHERE ma_kh = @ma_kh
    UNION ALL SELECT ma_sp, 10 FROM comment      WHERE ma_kh = @ma_kh
)
SELECT sp.ma_sp, sp.ten_sp, SUM(ui.score) AS total_score
FROM user_interest ui
JOIN san_pham sp ON ui.ma_sp = sp.ma_sp
GROUP BY sp.ma_sp, sp.ten_sp
ORDER BY total_score DESC
LIMIT 10;            -- the sheet has no limit; 10 keeps the output short

-- =====================================================================
-- Cách 2: Gợi ý sản phẩm cùng danh mục (Sheet B71-B100)
--   Requirement: find the category the customer views most, then suggest products of it
--   ("đây là cách dùng nhiều ở Tiki, Shopee").
--   Differs from sheet 3, section 3b: here the category comes from THIS customer's views.
--   ORDER BY RAND() (the sheet's NEWID()) gives a different 10 on every run.
-- =====================================================================
SET @ma_kh = 100;
WITH favorite_category AS (
    SELECT sp.ma_dm, COUNT(*) AS total_action
    FROM view_history vh
    JOIN san_pham sp ON vh.ma_sp = sp.ma_sp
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

-- =====================================================================
-- Cách 3: Recommendation dựa trên sản phẩm thường mua cùng (Sheet B102-B126)
--   Requirement: the customer just bought iPhone 16 (ma_sp = 1); find what is bought with it
--   (AirPods, Apple Watch, MagSafe in the sheet). Same query as sheet 3, section 4b.
-- =====================================================================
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
-- Cách 4: Hybrid Recommendation (Khuyến nghị) (Sheet B128-B194)
--   Requirement: take the customer's top 3 favourite categories (by views), drop what was already
--   bought, and rank the rest by rating * 10 + views * 0.1 + likes * 0.5. Rating defaults to 4 when missing.
--   Change from the sheet: the sheet joins Rating, ViewHistory and ProductLike in ONE query, which
--   multiplies rows (it needs COUNT(DISTINCT ...) to repair that). Here each signal is totalled in its
--   own CTE first. The score formula is the same.
-- =====================================================================
SET @ma_kh = 100;
WITH purchased AS (
    SELECT DISTINCT ct.MaSP AS ma_sp
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
    WHERE hd.ma_kh = @ma_kh
),
favorite_category AS (
    SELECT sp.ma_dm, COUNT(*) AS weight
    FROM view_history vh
    JOIN san_pham sp ON vh.ma_sp = sp.ma_sp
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
       ROUND(COALESCE(rt.avg_rating, 4) * 10
           + COALESCE(vw.views, 0) * 0.1
           + COALESCE(lk.likes, 0) * 0.5, 1) AS score
FROM san_pham sp
JOIN favorite_category fc ON sp.ma_dm = fc.ma_dm
LEFT JOIN rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN vw ON vw.ma_sp = sp.ma_sp
LEFT JOIN lk ON lk.ma_sp = sp.ma_sp
WHERE sp.ma_sp NOT IN (SELECT ma_sp FROM purchased)
ORDER BY score DESC
LIMIT 20;

-- =====================================================================
-- Cách 5: Collaborative Filtering bằng SQL (Sheet B196-B224)
--   Requirement: find customers who behave like customer 100 (same products bought), then recommend
--   what they bought ("User 100 giống User 235; 235 mua Apple Watch, so recommend Apple Watch").
--   The sheet stops at the similar users (5a). 5b adds the recommended products (same as sheet 3, 5a/5b).
--   The similar user will not be 235 here: the sheet's numbers are an example, your data is generated.
-- =====================================================================
-- 5a. Customers most similar to customer 100 (number of shared products)
SET @ma_kh = 100;
WITH user_product AS (
    SELECT DISTINCT hd.ma_kh, ct.MaSP AS ma_sp
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
)
SELECT b.ma_kh AS similar_user, COUNT(*) AS similarity
FROM user_product a
JOIN user_product b ON a.ma_sp = b.ma_sp AND a.ma_kh <> b.ma_kh
WHERE a.ma_kh = @ma_kh
GROUP BY b.ma_kh
ORDER BY similarity DESC, b.ma_kh
LIMIT 20;

-- 5b. Recommend: what those 20 customers bought and customer 100 has not
SET @ma_kh = 100;
WITH user_product AS (
    SELECT DISTINCT hd.ma_kh, ct.MaSP AS ma_sp
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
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
-- Truy vấn Recommendation hoàn chỉnh nhất (Demo AI) (Sheet B226-B277)
--   Requirement: view vw_PersonalizedRecommendation with
--   score = rating * 10 + views * 0.05 + likes * 0.2 + comments * 0.1, then the top 20.
--   NOTE: this view has no customer column, so every customer sees the same list. As the sheet writes it,
--   it is a "popularity + quality" score, not a personal one. Cách 1 and Cách 4 are the personal ones.
--   Change from the sheet: AVG(CAST(SoSao AS FLOAT)) becomes AVG(so_sao); MySQL's AVG already
--   returns a decimal, and CAST(... AS FLOAT) is not needed.
-- =====================================================================
CREATE OR REPLACE VIEW vw_personalized_recommendation AS
SELECT sp.ma_sp, sp.ten_sp, sp.ma_dm,
       COALESCE(rt.avg_rating, 0) * 10
     + COALESCE(vh.views, 0)      * 0.05
     + COALESCE(lk.likes, 0)      * 0.2
     + COALESCE(cm.comments, 0)   * 0.1 AS recommendation_score
FROM san_pham sp
LEFT JOIN (SELECT ma_sp, AVG(so_sao) AS avg_rating FROM rating GROUP BY ma_sp) rt ON rt.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS views         FROM view_history GROUP BY ma_sp) vh ON vh.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS likes         FROM product_like GROUP BY ma_sp) lk ON lk.ma_sp = sp.ma_sp
LEFT JOIN (SELECT ma_sp, COUNT(*) AS comments      FROM comment      GROUP BY ma_sp) cm ON cm.ma_sp = sp.ma_sp;

-- Use it (the sheet's last query):
SELECT *
FROM vw_personalized_recommendation
ORDER BY recommendation_score DESC
LIMIT 20;
