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
