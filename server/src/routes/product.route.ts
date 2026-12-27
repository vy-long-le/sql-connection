import type { IncomingMessage, ServerResponse } from "node:http";
import {
  getProducts,
  getTrendingProducts,
  getPersonalizedProducts,
  getBestSellers,
  getRevenueByCategory,
  getRevenueByMonth,
  getCustomerSegment,
  getBoughtTogether,
} from "../controllers/product.controller.js";

function validateLimit(n: string | null): number | undefined {
  if (n === null) {
    return 10;
  }

  const limit = Number(n);

  if (!Number.isSafeInteger(limit)) {
    return;
  }

  if (limit < 1 || limit > 50) {
    return;
  }

  return limit;
}

function validateProductId(n: string | null): number | undefined {
  if (n === null) return;

  const productId = Number(n);

  if (!Number.isSafeInteger(productId)) return;

  if (productId <= 0) return;

  return productId;
}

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
    const rawLimit = url.searchParams.get("limit");
    const limit = validateLimit(rawLimit);
    if (!limit) {
      res.writeHead(400);
      res.end("Valid limit required");
      return true;
    }
    await getBestSellers(req, res, limit);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/revenue-by-category") {
    await getRevenueByCategory(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/revenue-by-month") {
    await getRevenueByMonth(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/customer-segments") {
    await getCustomerSegment(req, res);
    return true;
  }

  if (req.method === "GET" && url.pathname === "/api/bought-together") {
    const rawProductId = url.searchParams.get("product_id");
    const productId = validateProductId(rawProductId);

    if (!productId) {
      res.writeHead(400);
      res.end("Valid product_id required");
      return true;
    }

    await getBoughtTogether(req, res, productId);
    return true;
  }

  return false;
}
