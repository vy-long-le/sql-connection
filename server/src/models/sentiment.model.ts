import type { RowDataPacket } from "mysql2/promise";

export interface SentimentLabelData extends RowDataPacket {
  sentiment_label: SentimentLabel;
  comments: number;
}

export type SentimentLabel = "Positive" | "Neutral" | "Negative";
