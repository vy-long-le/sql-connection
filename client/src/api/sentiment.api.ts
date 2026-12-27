import type {
  SentimentLabelData,
  SentimentLabel,
  PositiveKeywordData,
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
