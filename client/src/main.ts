import {
  fetchProducts,
  fetchTrendingProducts,
  fetchPersonalizedProducts,
} from "./api/products.api";
import { priceRangeChart } from "./charts/price-range";
import type { Product } from "./types/product.types";
import { domMap } from "./dom";
import { createCard } from "./products/cards";

localStorage.setItem("user_id", String(100));

async function loadProducts() {
  try {
    const products: Product[] = await fetchProducts();
    domMap.status.textContent = "";
    domMap.count.textContent = `${products.length} products`;
    domMap["product-list"].replaceChildren(...products.map(createCard));
  } catch (error) {
    domMap.status.textContent = `Could not load products: ${error instanceof Error ? error.message : String(error)}`;
    domMap.status.classList.add("error");
  }
}

async function loadTrendingProducts() {
  try {
    const products: Product[] = await fetchTrendingProducts();
    domMap.status.textContent = "";
    domMap["product-list-trending"].replaceChildren(
      ...products.map(createCard),
    );
  } catch (error) {
    domMap.status.textContent = `Could not load products: ${error instanceof Error ? error.message : String(error)}`;
    domMap.status.classList.add("error");
  }
}

async function loadPersonalizedProducts() {
  try {
    const userId: number = Number(localStorage.getItem("user_id"));
    const products: Product[] = await fetchPersonalizedProducts(userId);
    domMap.status.textContent = "";
    domMap["product-personalized"].replaceChildren(...products.map(createCard));
  } catch (error) {
    domMap.status.textContent = `Could not load products: ${error instanceof Error ? error.message : String(error)}`;
    domMap.status.classList.add("error");
  }
}

priceRangeChart();
await loadPersonalizedProducts();
await loadTrendingProducts();
await loadProducts();
