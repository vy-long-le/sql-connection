import { bestSellersChart } from "./best-sellers";
import { revenueByCategoryChart } from "./revenue-by-category";
import { revenueByMonthChart } from "./revenue-by-month";

export function chartsInit() {
  bestSellersChart();
  revenueByCategoryChart();
  revenueByMonthChart();
}

export const chartMap = {
  "best-sellers": bestSellersChart,
  "revenue-by-category": revenueByCategoryChart,
  "revenue-by-month": revenueByMonthChart,
} as const satisfies Record<string, () => Promise<unknown>>;
