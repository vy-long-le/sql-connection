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
const productAvgSentimentCanvasEl = getElementById<HTMLCanvasElement>(
  "chart-top-sentiment",
);
const productAvgSentimentStatusEl = getElementById<HTMLElement>(
  "top-sentiment-status",
);

export const domMap = {
  "chart-sentiment-labels": sentimentLabelsChartEl,
  "sentiment-labels-status": sentimentLabelsStatusEl,
  "chart-praise-words": positiveKeywordsCanvasEl,
  "praise-words-status": positiveKeywordsStatusEl,
  "chart-top-sentiment": productAvgSentimentCanvasEl,
  "top-sentiment-status": productAvgSentimentStatusEl,
} as const satisfies Record<string, HTMLElement>;
