import { sentimentLabelsChart } from "./sentiment-labels";

export const chartMap = {
  "sentiment-labels": sentimentLabelsChart,
} as const satisfies Record<string, () => Promise<unknown>>;

export function chartsInit() {
  Object.values(chartMap).forEach((chart) => chart());
}
