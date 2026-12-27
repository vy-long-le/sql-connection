import { domMap } from "../dom";
import { fetchBoughtTogether, fetchProducts } from "../api/products.api";
import type {
  SelectedProduct,
  BoughtTogetherResult,
} from "../types/product.types";

export async function loadSelectProducts() {
  const selectEl = domMap["pair-product"];
  const statusEl = domMap["pair-status"];

  try {
    const data = await fetchProducts();
    const options: SelectedProduct[] = data.map((d) => ({
      ma_sp: d.ma_sp,
      ten_sp: d.ten_sp,
    }));

    for (const opt of options) {
      const optionEl = document.createElement("option");
      optionEl.value = String(opt.ma_sp);
      optionEl.textContent = opt.ten_sp ?? "Unknown Product";
      optionEl.dataset.id = String(opt.ma_sp) ?? null;

      selectEl.append(optionEl);
    }
  } catch (error) {
    statusEl.hidden = false;
    statusEl.textContent = "could not load";
    console.error(error);
  }
}

export async function loadBoughtTogetherTbl(productId: string | null) {
  const tableRow = domMap["pair-rows"];
  const statusEl = domMap["pair-status"];
  tableRow.replaceChildren();

  try {
    if (Number(productId) === 0) {
      statusEl.hidden = false;
      statusEl.textContent = "Chọn một sản phẩm để xem kết quả.";
      return;
    }
    const data: BoughtTogetherResult[] = await fetchBoughtTogether(productId);

    if (data.length === 0) {
      statusEl.hidden = false;
      statusEl.textContent = "Không tìm thấy cặp";
      return;
    }

    for (const d of data) {
      const rowEl = document.createElement("tr");
      const tenSpCell = document.createElement("td");
      const confidenceCell = document.createElement("td");
      const liftCell = document.createElement("td");

      tenSpCell.textContent = d.ten_sp ?? "Unknown Product";
      confidenceCell.textContent = String(d.confidence);
      liftCell.textContent = String(d.lift);

      rowEl.append(tenSpCell, confidenceCell, liftCell);
      tableRow.append(rowEl);
    }
    statusEl.hidden = true;
  } catch (error) {
    statusEl.hidden = false;
    statusEl.textContent = "could not load";
    console.error(error);
  }
}
