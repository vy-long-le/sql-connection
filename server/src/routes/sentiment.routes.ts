import { IncomingMessage, ServerResponse } from "node:http";
import {
  getSentimentLabels,
  getPositiveKeywords,
  getProductAvgSentiment,
  getProductAvgSentimentWorst,
  getProductRatingSentiment,
  getProductPositiveNegativeComment,
  getRecommendationScore,
} from "../controllers/sentiment.controllers.js";

export async function sentimentRoutes(
  req: IncomingMessage,
  res: ServerResponse,
): Promise<boolean> {
  const url = new URL(req.url ?? "/", "http://localhost");

  if (req.method === "GET" && url.pathname === "/api/sentiment-labels") {
    await getSentimentLabels(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/positive-keywords") {
    await getPositiveKeywords(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/product-avg-sentiment") {
    await getProductAvgSentiment(req, res);
    return true;
  }

  if (
    req.method === "GET" &&
    url.pathname === "/api/product-avg-sentiment-worst"
  ) {
    await getProductAvgSentimentWorst(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/rating-sentiment") {
    await getProductRatingSentiment(req, res);
    return true;
  }

  if (
    req.method === "GET" &&
    url.pathname === "/api/positive-negative-comment"
  ) {
    await getProductPositiveNegativeComment(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/recommendation-score") {
    await getRecommendationScore(req, res);
    return true;
  }

  return false;
}
