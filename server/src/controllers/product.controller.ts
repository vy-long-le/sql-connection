import { ServerResponse, IncomingMessage } from "node:http";
import {
  findAll,
  listTrendingProducts,
  personalizedProducts,
  bestSellerProducts,
  revenueByCategory,
  revenueByMonth,
} from "../repositories/product.repository.js";
import { customerSegment, boughtTogether } from "../service/product.service.js";

export async function getProducts(
  req: IncomingMessage,
  res: ServerResponse,
): Promise<void> {
  const products = await findAll(20);
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(products));
}

export async function getTrendingProducts(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const products = await listTrendingProducts(14);
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(products));
}

export async function getPersonalizedProducts(
  req: IncomingMessage,
  res: ServerResponse,
  userId: number,
) {
  if (userId) {
    const products = await personalizedProducts(userId);
    res.writeHead(200, {
      "content-type": "application/json; charset=utf-8",
    });
    res.end(JSON.stringify(products));
  }
}

export async function getBestSellers(
  req: IncomingMessage,
  res: ServerResponse,
  limit: number,
) {
  const products = await bestSellerProducts(limit);
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(products));
}

export async function getRevenueByCategory(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const data = await revenueByCategory();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(data));
}

export async function getRevenueByMonth(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const data = await revenueByMonth();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(data));
}

export async function getCustomerSegment(
  req: IncomingMessage,
  res: ServerResponse,
) {
  const data = await customerSegment();
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(data));
}

export async function getBoughtTogether(
  req: IncomingMessage,
  res: ServerResponse,
  productId: number,
) {
  const data = await boughtTogether(productId);
  res.writeHead(200, {
    "content-type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(data));
}

// async function sendReq<T, X>(
//   req: IncomingMessage,
//   res: ServerResponse,
//   callback: () => X,
//   param?: T,
// ) {
//   if (param) {
//     const products = await callback();
//   }
// }
