import {
  fetchProducts,
  fetchTrendingProducts,
  fetchPersonalizedProducts,
} from "../api/products.api";
import type { Product } from "../types/product.types";
import { domMap } from "../dom";
import { createCard } from "../products/cards";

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

export async function productsInit(): Promise<void> {
  await loadProducts();
  await loadTrendingProducts();
  await loadPersonalizedProducts();
}
