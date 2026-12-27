function getElementById<T extends HTMLElement = HTMLElement>(id: string): T {
  const element = document.querySelector<T>(`#${id}`);

  if (!element) throw new Error(`Can not get element with id ${id}`);

  return element;
}

const statusEl = getElementById("status");
const countEl = getElementById("count");
const listEl = getElementById("product-list");
const trendingListEl = getElementById("product-list-trending");
const personalizedListEl = getElementById("product-personalized");
const priceRangeChartEl =
  getElementById<HTMLCanvasElement>("chart-best-sellers");
const priceRangeStatusEl = getElementById("best-status");
const bestLimitInp = getElementById<HTMLInputElement>("best-limit");
const revenueByCategoryEl = getElementById<HTMLCanvasElement>("chart-category");
const revenueByCategoryStatusEl =
  getElementById<HTMLElement>("category-status");
const revenueByMonthEl = getElementById<HTMLCanvasElement>("chart-month");
const revenueByMonthStatusEl = getElementById<HTMLElement>("month-status");
const customerSegmentCanvasEl =
  getElementById<HTMLCanvasElement>("chart-segments");
const customerSegmentStatusEl = getElementById<HTMLElement>("segments-status");
const pairProductSelectEl = getElementById<HTMLSelectElement>("pair-product");
const pairProductRowsTbl = getElementById<HTMLTableSectionElement>("pair-rows");
const pairProductStatusEl = getElementById("pair-status");

export const domMap = {
  status: statusEl,
  count: countEl,
  "product-list": listEl,
  "product-list-trending": trendingListEl,
  "product-personalized": personalizedListEl,
  "chart-best-sellers": priceRangeChartEl,
  "best-status": priceRangeStatusEl,
  "best-limit": bestLimitInp,
  "chart-category": revenueByCategoryEl,
  "category-status": revenueByCategoryStatusEl,
  "chart-month": revenueByMonthEl,
  "month-status": revenueByMonthStatusEl,
  "chart-segments": customerSegmentCanvasEl,
  "segments-status": customerSegmentStatusEl,
  "pair-product": pairProductSelectEl,
  "pair-rows": pairProductRowsTbl,
  "pair-status": pairProductStatusEl,
} as const satisfies Record<string, HTMLElement>;
