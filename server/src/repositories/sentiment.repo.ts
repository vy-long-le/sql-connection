import { pool } from "../config/database.js";
import type {
  SentimentLabelData,
  PositiveKeywordData,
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
