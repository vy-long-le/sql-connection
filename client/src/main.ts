import { priceRangeChart } from "./charts/price-range";
import { productsInit } from "./products/load.products";

localStorage.setItem("user_id", String(100));

priceRangeChart();
await productsInit();
