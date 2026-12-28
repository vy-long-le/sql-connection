import { sentimentLabelsChart } from "./sentiment-labels";
import { positiveKeywordsChart } from "./positive-keywords";
import { productAverageSentimentChart } from "./avg-sentiment";
import { bestWorstChart } from "./best-worst";
import { productRatingSentimentChart } from "./rating-sentiment";
import { productPositiveNegativeCommentChart } from "./positive-negative-comment";
import { recommendationScoreChart } from "./recommendation-score";
import { fiveSignalsRadarChart } from "./five-signals";

export const chartMap = {
  "sentiment-labels": sentimentLabelsChart,
  "positive-keywords": positiveKeywordsChart,
  "avg-sentiment": productAverageSentimentChart,
  "best-worst": bestWorstChart,
  "rating-sentiment": productRatingSentimentChart,
  "positive-negative-comment": productPositiveNegativeCommentChart,
  "recommendation-score": recommendationScoreChart,
  "five-signals": fiveSignalsRadarChart,
} as const satisfies Record<string, () => Promise<unknown>>;

export function chartsInit() {
  Object.values(chartMap).forEach((chart) => chart());
}
