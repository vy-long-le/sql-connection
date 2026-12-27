import type {
  SentimentLabelData,
  SentimentLabel,
} from "../types/sentiment.types";

export async function fetchSentimentLabels(): Promise<SentimentLabelData[]> {
  const response = await fetch("/api/sentiment-labels");

  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }

  const data: SentimentLabelData[] = await response.json();
  return data;
}
