import { pool } from "../config/database.js";
import type { SentimentLabelData } from "../models/sentiment.model.js";

export async function sentimentLabels() {
  const [rows] = await pool.query<SentimentLabelData[]>(`
    SELECT sentiment_label, COUNT(*) AS comments
      FROM comment_sentiment
    GROUP BY sentiment_label
    ORDER BY comments DESC
    `);

  return rows;
}
