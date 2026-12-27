import { getElementById } from "./shared/helpers/getElementById";

const sentimentLabelsChartEl = getElementById<HTMLCanvasElement>(
  "chart-sentiment-labels",
);
const sentimentLabelsStatusEl = getElementById<HTMLElement>(
  "sentiment-labels-status",
);
const positiveKeywordsCanvasEl =
  getElementById<HTMLCanvasElement>("chart-praise-words");
const positiveKeywordsStatusEl = getElementById<HTMLElement>(
  "praise-words-status",
);

export const domMap = {
  "chart-sentiment-labels": sentimentLabelsChartEl,
  "sentiment-labels-status": sentimentLabelsStatusEl,
  "chart-praise-words": positiveKeywordsCanvasEl,
  "praise-words-status": positiveKeywordsStatusEl,
} as const satisfies Record<string, HTMLElement>;
