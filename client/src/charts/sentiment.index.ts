import { sentimentLabelsChart } from "./sentiment-labels";
import { positiveKeywordsChart } from "./positive-keywords";
import { productAverageSentimentChart } from "./avg-sentiment";
import { bestWorstChart } from "./best-worst";

export const chartMap = {
  "sentiment-labels": sentimentLabelsChart,
  "positive-keywords": positiveKeywordsChart,
  "avg-sentiment": productAverageSentimentChart,
  "best-worst": bestWorstChart,
} as const satisfies Record<string, () => Promise<unknown>>;

export function chartsInit() {
  Object.values(chartMap).forEach((chart) => chart());
}
