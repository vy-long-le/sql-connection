import { bestSellersChart } from "./charts/best-sellers";
import { revenueByCategoryChart } from "./charts/revenue-by-category";
import { productsInit } from "./products/load.products";
import { domMap } from "./dom";

localStorage.setItem("user_id", String(100));

bestSellersChart();
revenueByCategoryChart();
await productsInit();

const limitInp = domMap["best-limit"];
limitInp.addEventListener("change", () => bestSellersChart());
