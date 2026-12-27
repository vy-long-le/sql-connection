export interface SentimentLabelData {
  sentiment_label: SentimentLabel;
  comments: number;
}

export type SentimentLabel = "Positive" | "Neutral" | "Negative";

export interface PositiveKeywordData {
  extracted_keyword: string;
  frequency: number;
}

export interface ProductAverageSentiment {
  ten_sp: string | null;
  avg_sentiment: number;
}
