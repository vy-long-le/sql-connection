import { IncomingMessage, ServerResponse } from "node:http";
import { sentimentLabels } from "../repositories/sentiment.repo.js";
import type { SentimentLabelData } from "../models/sentiment.model.js";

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
