import type { RowDataPacket } from "mysql2/promise";

export interface SentimentLabelData extends RowDataPacket {
  sentiment_label: SentimentLabel;
  comments: number;
}

export type SentimentLabel = "Positive" | "Neutral" | "Negative";

export interface PositiveKeywordData extends RowDataPacket {
  extracted_keyword: string;
  frequency: number;
}

export interface ProductAverageSentiment extends RowDataPacket {
  ten_sp: string | null;
  avg_sentiment: number;
}

export interface RatingSentimentData extends RowDataPacket {
  ten_sp: string | null;
  rating_score: number | null;
  sentiment_score: number | null;
}

export interface PositiveNegativeComment extends RowDataPacket {
  ten_sp: string | null;
  positive_comment: number | null;
  negative_comment: number | null;
}

export interface RecommendationScore extends RowDataPacket {
  ten_sp: string | null;
  total_like: number | null;
  total_share: number | null;
  total_view: number | null;
  recommendation_score: number | null;
}
