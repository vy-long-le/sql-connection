import { getElementById } from "./shared/helpers/getElementById";

const sentimentLabelsChartEl = getElementById<HTMLCanvasElement>(
  "chart-sentiment-labels",
);
const sentimentLabelsStatusEl = getElementById<HTMLElement>(
  "sentiment-labels-status",
);

export const domMap = {
  "chart-sentiment-labels": sentimentLabelsChartEl,
  "sentiment-labels-status": sentimentLabelsStatusEl,
} as const satisfies Record<string, HTMLElement>;
