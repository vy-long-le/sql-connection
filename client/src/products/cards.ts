import type { Product } from "../types/product.types";

const money = new Intl.NumberFormat("vi-VN", {
  style: "currency",
  currency: "VND",
});

export function createCard(product: Product) {
  const card = document.createElement("article");
  card.className = "product-card";

  const thumb = document.createElement("div");
  thumb.className = "product-thumb";
  thumb.textContent = " 📱 ";

  const body = document.createElement("div");
  body.className = "product-body";

  const brand = document.createElement("span");
  brand.className = "product-brand";
  brand.textContent = product.thuong_hieu ?? "No Brand";

  const name = document.createElement("h3");
  name.className = "product-name";
  name.textContent = product.ten_sp ?? "Unnamed Product";

  const price = document.createElement("p");
  price.className = "product-price";
  price.textContent =
    product.gia === null ? "Price Unknown" : money.format(product.gia);

  if (product.tong_ban_tuan != null) {
    const totalSell = document.createElement("p");
    totalSell.className = "total-sell";
    totalSell.textContent = String(product.tong_ban_tuan);
    body.append(totalSell);
  }

  body.append(brand, name, price);
  card.append(thumb, body);

  return card;
}
