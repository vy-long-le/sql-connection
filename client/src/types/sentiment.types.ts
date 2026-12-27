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

export interface RatingSentimentData {
  ten_sp: string | null;
  rating_score: number | null;
  sentiment_score: number | null;
}

export interface PositiveNegativeComment {
  ten_sp: string | null;
  positive_comment: number | null;
  negative_comment: number | null;
}
