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

export interface RecommendationScore {
  ten_sp: string | null;
  total_like: number | null;
  total_share: number | null;
  total_view: number | null;
  avg_rating: number | null;
  avg_sentiment: number | null;
  recommendation_score: number | null;
}
