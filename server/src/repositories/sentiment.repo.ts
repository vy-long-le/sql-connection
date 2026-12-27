import { pool } from "../config/database.js";
import type {
  SentimentLabelData,
  PositiveKeywordData,
  ProductAverageSentiment,
  RatingSentimentData,
  PositiveNegativeComment,
} from "../models/sentiment.model.js";

export async function sentimentLabels() {
  const [rows] = await pool.query<SentimentLabelData[]>(`
    SELECT sentiment_label, COUNT(*) AS comments
      FROM comment_sentiment
    GROUP BY sentiment_label
    ORDER BY comments DESC
    `);

  return rows;
}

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
