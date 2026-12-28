import type {
  SentimentLabelData,
  PositiveKeywordData,
  ProductAverageSentiment,
  RatingSentimentData,
  PositiveNegativeComment,
  RecommendationScore,
} from "../types/sentiment.types";

export async function fetchSentimentLabels(): Promise<SentimentLabelData[]> {
  const response = await fetch("/api/sentiment-labels");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: SentimentLabelData[] = await response.json();
  return data;
}

export async function fetchPositiveKeywords() {
  const response = await fetch("/api/positive-keywords");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: PositiveKeywordData[] = await response.json();
  return data;
}

export async function fetchProductAverageSentiment() {
  const response = await fetch("/api/product-avg-sentiment");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: ProductAverageSentiment[] = await response.json();
  return data;
}

export async function fetchProductAverageSentimentWorst() {
  const response = await fetch("/api/product-avg-sentiment-worst");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: ProductAverageSentiment[] = await response.json();
  return data;
}

export async function fetchProductRatingSentiment() {
  const response = await fetch("/api/rating-sentiment");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: RatingSentimentData[] = await response.json();
  return data;
}

export async function fetchProductPositiveNegativeComment() {
  const response = await fetch("/api/positive-negative-comment");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: PositiveNegativeComment[] = await response.json();
  return data;
}

export async function fetchRecommendationScore() {
  const response = await fetch("/api/recommendation-score");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: RecommendationScore[] = await response.json();
  return data;
}
