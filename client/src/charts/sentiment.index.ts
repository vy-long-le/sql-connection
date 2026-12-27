import { sentimentLabelsChart } from "./sentiment-labels";
import { positiveKeywordsChart } from "./positive-keywords";

export const chartMap = {
  "sentiment-labels": sentimentLabelsChart,
  "positive-keywords": positiveKeywordsChart,
} as const satisfies Record<string, () => Promise<unknown>>;

export function chartsInit() {
  Object.values(chartMap).forEach((chart) => chart());
}
