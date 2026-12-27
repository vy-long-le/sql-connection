import type {
  Product,
  BestSeller,
  RevenueByCategory,
  RevenueByMonth,
  CustomerSegment,
  BoughtTogetherResult,
} from "../types/product.types";

export async function fetchProducts(): Promise<Product[]> {
  const response = await fetch("/api/products");
  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }
  const products: Product[] = await response.json();
  return products;
}

export async function fetchTrendingProducts(): Promise<Product[]> {
  const response = await fetch("/api/trending-products");
  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }
  const products: Product[] = await response.json();
  return products;
}

export async function fetchPersonalizedProducts(
  userId: number,
): Promise<Product[]> {
  const response = await fetch(
    `/api/personalized-products?user_id=${encodeURIComponent(userId)}`,
  );
  if (!response.ok) {
    throw new Error(`Server answered ${response.status}`);
  }
  const products: Product[] = await response.json();
  return products;
}

export async function fetchBestSellers(
  limit: string | null,
): Promise<BestSeller[]> {
  const response = await fetch(`/api/best-sellers?limit=${limit}`);
  if (!response.ok) throw new Error(`Server answered ${response.status}`);

  const products: BestSeller[] = await response.json();
  return products;
}

export async function fetchRevenueByCategory(): Promise<RevenueByCategory[]> {
  const response = await fetch(`/api/revenue-by-category`);
  if (!response.ok) throw new Error(`Server answered ${response.status}`);

  const revenues: RevenueByCategory[] = await response.json();
  return revenues;
}

export async function fetchRevenueByMonth(): Promise<RevenueByMonth[]> {
  const response = await fetch(`/api/revenue-by-month`);
  if (!response.ok) throw new Error(`Server answered ${response.status}`);

  const revenues: RevenueByMonth[] = await response.json();
  return revenues;
}

export async function fetchCustomerSegment(): Promise<CustomerSegment[]> {
  const response = await fetch(`/api/customer-segments`);
  if (!response.ok) throw new Error(`Server answered ${response.status}`);

  const results: CustomerSegment[] = await response.json();
  return results;
}

export async function fetchBoughtTogether(
  productId: string | null,
): Promise<BoughtTogetherResult[]> {
  if (Number(productId) === 0) {
    return [];
  }
  const response = await fetch(`api/bought-together?product_id=${productId}`);

  if (!response.ok) throw new Error(`Server answered ${response.status}`);

  const result: BoughtTogetherResult[] = await response.json();
  return result;
}
