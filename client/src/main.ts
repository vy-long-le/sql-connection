import { bestSellersChart } from "./charts/best-sellers";
import { productsInit } from "./products/load.products";

localStorage.setItem("user_id", String(100));

bestSellersChart();
await productsInit();
