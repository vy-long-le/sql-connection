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
const bestWorstCanvasEl = getElementById<HTMLCanvasElement>("chart-best-worst");
const bestWorstStatusEl = getElementById<HTMLElement>("best-worst-status");
const ratingSentimentCanvasEl = getElementById<HTMLCanvasElement>(
  "chart-rating-sentiment",
);
const ratingSentimentStatusEl = getElementById<HTMLElement>(
  "rating-sentiment-status",
);
const positiveNegativeCommentCanvasEl = getElementById<HTMLCanvasElement>(
  "chart-comment-split",
);
const positiveNegativeCommentStatusEl = getElementById<HTMLElement>(
  "comment-split-status",
);
const recommendationScoreCanvasEl =
  getElementById<HTMLCanvasElement>("chart-bubble");
const recommendationScoreStatusEl =
  getElementById<HTMLElement>("bubble-status");
const chartRadarCanvasEl = getElementById<HTMLCanvasElement>("chart-radar");
const chartRadarStatusEl = getElementById<HTMLElement>("radar-status");

export const domMap = {
  "chart-sentiment-labels": sentimentLabelsChartEl,
  "sentiment-labels-status": sentimentLabelsStatusEl,
  "chart-praise-words": positiveKeywordsCanvasEl,
  "praise-words-status": positiveKeywordsStatusEl,
  "chart-top-sentiment": productAvgSentimentCanvasEl,
  "top-sentiment-status": productAvgSentimentStatusEl,
  "chart-best-worst": bestWorstCanvasEl,
  "best-worst-status": bestWorstStatusEl,
  "chart-rating-sentiment": ratingSentimentCanvasEl,
  "rating-sentiment-status": ratingSentimentStatusEl,
  "chart-comment-split": positiveNegativeCommentCanvasEl,
  "comment-split-status": positiveNegativeCommentStatusEl,
  "chart-bubble": recommendationScoreCanvasEl,
  "bubble-status": recommendationScoreStatusEl,
  "chart-radar": chartRadarCanvasEl,
  "radar-status": chartRadarStatusEl,
} as const satisfies Record<string, HTMLElement>;
