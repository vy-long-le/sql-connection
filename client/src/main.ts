import { productsInit } from "./products/load.products";
import { chartsInit, chartMap } from "./charts/index";
import { domMap } from "./dom";
import {
  loadSelectProducts,
  loadBoughtTogetherTbl,
} from "./products/bought-together";

localStorage.setItem("user_id", String(100));

chartsInit();
loadSelectProducts();
await productsInit();

const limitInp = domMap["best-limit"];
const selectEl = domMap["pair-product"];

limitInp.addEventListener("change", () => chartMap["best-sellers"]());
selectEl.addEventListener("change", () => {
  loadBoughtTogetherTbl(selectEl.value);
});
