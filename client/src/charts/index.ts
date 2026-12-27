import { bestSellersChart } from "./best-sellers";
import { revenueByCategoryChart } from "./revenue-by-category";
import { revenueByMonthChart } from "./revenue-by-month";
import { customerSegmentChart } from "./customer-segments";

export function chartsInit() {
  bestSellersChart();
  revenueByCategoryChart();
  revenueByMonthChart();
  customerSegmentChart();
}

export const chartMap = {
  "best-sellers": bestSellersChart,
  "revenue-by-category": revenueByCategoryChart,
  "revenue-by-month": revenueByMonthChart,
  "customer-segments": customerSegmentChart,
} as const satisfies Record<string, () => Promise<unknown>>;
