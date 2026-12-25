import type { IncomingMessage, ServerResponse } from "node:http";
import {
  getProducts,
  getTrendingProducts,
  getPersonalizedProducts,
  getBestSellers,
} from "../controllers/product.controller.js";

export async function productRoutes(
  req: IncomingMessage,
  res: ServerResponse,
): Promise<boolean> {
  const url = new URL(req.url ?? "/", "http://localhost");
  if (req.method === "GET" && url.pathname === "/api/products") {
    await getProducts(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/trending-products") {
    await getTrendingProducts(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/personalized-products") {
    const rawUserId = url.searchParams.get("user_id");
    const userId = Number(rawUserId);

    if (!userId || !Number.isInteger(userId) || userId <= 0) {
      res.writeHead(400);
      res.end("Valid user_id required");
      return true;
    }

    await getPersonalizedProducts(req, res, userId);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/best-sellers") {
    await getBestSellers(req, res);
    return true;
  }

  return false;
}
