import { IncomingMessage, ServerResponse } from "node:http";
import {
  sentimentLabels,
  positiveKeywords,
  productAvgSentiment,
  productAvgSentimentWorst,
  productRatingSentiment,
  productPositiveNegativeComment,
} from "../repositories/sentiment.repo.js";
import type {
  SentimentLabelData,
  PositiveKeywordData,
  ProductAverageSentiment,
  RatingSentimentData,
  PositiveNegativeComment,
} from "../models/sentiment.model.js";

export async function getSentimentLabels(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const results: SentimentLabelData[] = await sentimentLabels();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(results));
}

export async function getPositiveKeywords(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const results: PositiveKeywordData[] = await positiveKeywords();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(results));
}

export async function getProductAvgSentiment(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const results: ProductAverageSentiment[] = await productAvgSentiment();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(results));
}

export async function getProductAvgSentimentWorst(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const results: ProductAverageSentiment[] = await productAvgSentimentWorst();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(results));
}

export async function getProductRatingSentiment(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const results: RatingSentimentData[] = await productRatingSentiment();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(results));
}

export async function getProductPositiveNegativeComment(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const results: PositiveNegativeComment[] =
    await productPositiveNegativeComment();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(results));
}
