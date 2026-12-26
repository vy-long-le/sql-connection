import { productsInit } from "./products/load.products";
import { chartsInit, chartMap } from "./charts/index";
import { domMap } from "./dom";

localStorage.setItem("user_id", String(100));

await chartsInit();
await productsInit();

const limitInp = domMap["best-limit"];
limitInp.addEventListener("change", () => chartMap["best-sellers"]());
