import { bestSellersChart } from "./charts/best-sellers";
import { productsInit } from "./products/load.products";
import { domMap } from "./dom";

localStorage.setItem("user_id", String(100));

bestSellersChart();
await productsInit();

const limitInp = domMap["best-limit"];
limitInp.addEventListener("change", () => bestSellersChart());
