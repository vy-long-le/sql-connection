import { IncomingMessage, ServerResponse } from "node:http";
import { getSentimentLabels } from "../controllers/sentiment.controllers.js";

export async function sentimentRoutes(
  req: IncomingMessage,
  res: ServerResponse,
): Promise<boolean> {
  const url = new URL(req.url ?? "/", "http://localhost");

  if (req.method === "GET" && url.pathname === "/api/sentiment-labels") {
    await getSentimentLabels(req, res);
    return true;
  }

  return false;
}
