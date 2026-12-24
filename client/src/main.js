localStorage.setItem("user_id", String(100));

const statusEl = document.querySelector("#status");
const countEl = document.querySelector("#count");
const listEl = document.querySelector("#product-list");
const trendingListEl = document.querySelector("#product-list-trending");
const personalizedListEl = document.querySelector("#product-personalized");

const money = new Intl.NumberFormat("vi-VN", {
  style: "currency",
  currency: "VND",
});

function createCard(product) {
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

async function loadProducts() {
  try {
    const response = await fetch("/api/products");
    if (!response.ok) {
      throw new Error(`Server answered ${response.status}`);
    }
    const products = await response.json();

    statusEl.textContent = "";
    countEl.textContent = `${products.length} products`;
    listEl.replaceChildren(...products.map(createCard));
  } catch (error) {
    statusEl.textContent = `Could not load products: ${error.message}`;
    statusEl.classList.add("error");
  }
}

async function loadTrendingProducts() {
  try {
    const response = await fetch("/api/trending-products");
    if (!response.ok) {
      throw new Error(`Server answered ${response.status}`);
    }
    const products = await response.json();
    statusEl.textContent = "";
    trendingListEl.replaceChildren(...products.map(createCard));
  } catch (error) {
    statusEl.textContent = `Could not load products: ${error.message}`;
    statusEl.classList.add("error");
  }
}

async function loadPersonalizedProducts() {
  try {
    const userId = localStorage.getItem("user_id");
    const response = await fetch(
      `/api/personalized-products?user_id=${encodeURIComponent(userId)}`,
    );
    if (!response.ok) {
      throw new Error(`Server answered ${response.status}`);
    }
    const products = await response.json();
    statusEl.textContent = "";
    personalizedListEl.replaceChildren(...products.map(createCard));
  } catch (error) {
    statusEl.textContent = `Could not load products: ${error.message}`;
    statusEl.classList.add("error");
  }
}

loadPersonalizedProducts();
loadTrendingProducts();
loadProducts();
