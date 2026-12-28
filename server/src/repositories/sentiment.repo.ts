import { pool } from "../config/database.js";
import type {
  SentimentLabelData,
  PositiveKeywordData,
  ProductAverageSentiment,
  RatingSentimentData,
  PositiveNegativeComment,
  RecommendationScore,
} from "../models/sentiment.model.js";

// Chart: "Khách nghĩ gì?" (doughnut). Query: database/queries/sheet_6.sql, search "-- 6c."
export async function sentimentLabels() {
  const [rows] = await pool.query<SentimentLabelData[]>(`
    SELECT sentiment_label, COUNT(*) AS comments
      FROM comment_sentiment
    GROUP BY sentiment_label
    ORDER BY comments DESC
    `);

  return rows;
}

// Chart: "Được khen về điều gì" (polar area). Query: database/queries/sheet_6.sql, search "-- 9. AI tìm nguyên nhân"
export async function positiveKeywords() {
  const [rows] = await pool.query<PositiveKeywordData[]>(`
    SELECT extracted_keyword, COUNT(*) AS frequency
      FROM comment_sentiment
    WHERE sentiment_label = 'Positive'
    GROUP BY extracted_keyword
    ORDER BY frequency DESC
    `);

  return rows;
}

// Chart: "Được yêu thích nhất" (horizontal bar), and the top 10 of "Tốt nhất và tệ nhất".
// Query: database/queries/sheet_6.sql, search "-- 8a"
export async function productAvgSentiment() {
  const [rows] = await pool.query<ProductAverageSentiment[]>(`
    SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 2) AS avg_sentiment, COUNT(*) AS comments
      FROM san_pham sp
      JOIN comment c            ON sp.ma_sp = c.ma_sp
      JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
      GROUP BY sp.ma_sp, sp.ten_sp
    ORDER BY avg_sentiment DESC, comments DESC
    LIMIT 10
    `);

  return rows;
}

// Chart: "Tốt nhất và tệ nhất" (diverging bar), bottom 5. Query: database/queries/sheet_5.sql, search "-- 5b. Worst 5"
export async function productAvgSentimentWorst() {
  const [rows] = await pool.query<ProductAverageSentiment[]>(`
    SELECT sp.ma_sp, sp.ten_sp, ROUND(AVG(cs.sentiment_score), 3) AS avg_sentiment, COUNT(*) AS so_comment
      FROM san_pham sp
      JOIN comment c ON sp.ma_sp = c.ma_sp
      JOIN comment_sentiment cs ON c.comment_id = cs.comment_id
      GROUP BY sp.ma_sp, sp.ten_sp
    ORDER BY avg_sentiment ASC
    LIMIT 5
    `);

  return rows;
}

// Chart: "Sao và lời nói có khớp?" (scatter). Query: database/queries/sheet_5.sql, search "-- 6a. Rating and sentiment"
export async function productRatingSentiment() {
  const [rows] = await pool.query<RatingSentimentData[]>(`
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
    LIMIT 20
    `);

  return rows;
}

// Chart: "Khen và chê theo sản phẩm" (stacked bar). Query: database/queries/sheet_6.sql, search "-- 11. Bảng AI Product Insight"
export async function productPositiveNegativeComment() {
  const [rows] = await pool.query<PositiveNegativeComment[]>(`
    SELECT sp.ten_sp, pi.*
      FROM product_insight pi
      JOIN san_pham sp ON sp.ma_sp = pi.ma_sp
    ORDER BY pi.positive_comment DESC
    LIMIT 10
    `);

  return rows;
}

// Chart: "Điểm gợi ý" (bubble) and "Ba món dẫn đầu" (radar). Query: database/queries/sheet_8.sql, search "-- 5b. The same idea"
export async function recommendationScore() {
  const [rows] = await pool.query<RecommendationScore[]>(`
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
LIMIT 10
    `);

  return rows;
}
